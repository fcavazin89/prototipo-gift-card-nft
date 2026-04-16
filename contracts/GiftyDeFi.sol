// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

// Interface do GiftyCard para integraÃ§Ã£o
interface IGiftyCard {
    function ownerOf(uint256 tokenId) external view returns (address);
    function getBalance(uint256 tokenId) external view returns (uint256);
    function tokenBoundAccounts(uint256 tokenId) external view returns (address);
}

/**
 * @title GiftyDeFi
 * @dev Contrato para funcionalidades DeFi do GIFTY
 * @notice Permite staking, emprÃ©stimos e geraÃ§Ã£o de rendimento para Gift Cards
 */
contract GiftyDeFi is Ownable {
    // Interface do GiftyCard
    IGiftyCard public immutable giftyCard;
    
    // EndereÃ§o do stablecoin (USDC)
    address public immutable stablecoin;
    
    // Taxa de administraÃ§Ã£o (em basis points, 100 = 1%)
    uint256 public adminFee = 50; // 0.5%
    
    // Rendimento diÃ¡rio base (em basis points)
    uint256 public dailyYield = 5; // 0.05%
    
    // Estrutura de staking
    struct Stake {
        uint256 amount;
        uint256 startTime;
        uint256 rewardDebt;
    }
    
    // Mapeamento de staking por tokenId
    mapping(uint256 => Stake) public stakes;
    
    // Total staked
    uint256 public totalStaked;
    
    // Estrutura de emprÃ©stimos
    struct Loan {
        uint256 amount;
        uint256 startTime;
        uint256 interestRate; // Taxa diÃ¡ria de juros em basis points
        uint256 duration; // DuraÃ§Ã£o em segundos
        bool active;
    }
    
    // Mapeamento de emprÃ©stimos por tokenId
    mapping(uint256 => Loan) public loans;
    
    // Eventos
    event Staked(uint256 indexed tokenId, address indexed owner, uint256 amount);
    event Unstaked(uint256 indexed tokenId, address indexed owner, uint256 amount, uint256 reward);
    event YieldUpdated(uint256 oldYield, uint256 newYield);
    event FeeUpdated(uint256 oldFee, uint256 newFee);
    event RewardsClaimed(uint256 indexed tokenId, uint256 amount);
    event LoanCreated(uint256 indexed tokenId, uint256 amount, uint256 interestRate, uint256 duration);
    event LoanRepaid(uint256 indexed tokenId, uint256 amount, uint256 interestPaid);
    event LoanDefaulted(uint256 indexed tokenId, uint256 amount);

    /**
     * @dev Construtor
     * @param _giftyCard EndereÃ§o do contrato GiftyCard
     * @param _stablecoin EndereÃ§o do stablecoin (USDC)
     */
    constructor(address _giftyCard, address _stablecoin) Ownable(msg.sender) {
        giftyCard = IGiftyCard(_giftyCard);
        stablecoin = _stablecoin;
    }

    /**
     * @dev Stake de saldo do Gift Card
     * @param tokenId ID do Gift Card
     */
    function stake(uint256 tokenId) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        
        // Obter saldo atual do Gift Card
        uint256 balance = giftyCard.getBalance(tokenId);
        require(balance > 0, "No balance to stake");
        
        // Transferir saldo para o contrato DeFi
        address tba = giftyCard.tokenBoundAccounts(tokenId);
        require(IERC20(stablecoin).transferFrom(tba, address(this), balance), "Transfer failed");
        
        // Calcular recompensas pendentes
        uint256 pending = _calculatePendingRewards(tokenId);
        
        // Atualizar staking
        stakes[tokenId] = Stake({
            amount: balance,
            startTime: block.timestamp,
            rewardDebt: pending
        });
        
        totalStaked += balance;
        
        emit Staked(tokenId, msg.sender, balance);
        
        // Se houver recompensas pendentes, creditar
        if (pending > 0) {
            _safeTransfer(msg.sender, pending);
            emit RewardsClaimed(tokenId, pending);
        }
    }

    /**
     * @dev Unstake e resgate do saldo + recompensas
     * @param tokenId ID do Gift Card
     */
    function unstake(uint256 tokenId) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        require(stakes[tokenId].amount > 0, "No stake");
        
        // Calcular recompensas
        uint256 pending = _calculatePendingRewards(tokenId);
        uint256 totalAmount = stakes[tokenId].amount + pending;
        
        // Taxa de administraÃ§Ã£o
        uint256 fee = (totalAmount * adminFee) / 10000;
        uint256 amountToTransfer = totalAmount - fee;
        
        // Atualizar staking
        delete stakes[tokenId];
        totalStaked -= stakes[tokenId].amount;
        
        // Transferir saldo de volta para a TBA
        address tba = giftyCard.tokenBoundAccounts(tokenId);
        require(IERC20(stablecoin).transfer(tba, amountToTransfer), "Transfer failed");
        
        emit Unstaked(tokenId, msg.sender, stakes[tokenId].amount, pending);
    }

    /**
     * @dev Claim de recompensas sem unstake
     * @param tokenId ID do Gift Card
     */
    function claimRewards(uint256 tokenId) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        require(stakes[tokenId].amount > 0, "No stake");
        
        // Calcular recompensas
        uint256 pending = _calculatePendingRewards(tokenId);
        require(pending > 0, "No rewards to claim");
        
        // Atualizar recompensas
        stakes[tokenId].rewardDebt += pending;
        
        // Transferir recompensas
        _safeTransfer(msg.sender, pending);
        
        emit RewardsClaimed(tokenId, pending);
    }

    /**
     * @dev Solicita um emprÃ©stimo usando o saldo do Gift Card como garantia
     * @param tokenId ID do Gift Card
     * @param amount Valor do emprÃ©stimo
     * @param interestRate Taxa diÃ¡ria de juros (em basis points)
     * @param duration DuraÃ§Ã£o do emprÃ©stimo em segundos
     */
    function requestLoan(
        uint256 tokenId,
        uint256 amount,
        uint256 interestRate,
        uint256 duration
    ) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        require(amount > 0, "Amount must be > 0");
        require(interestRate > 0 && interestRate <= 100, "Invalid interest rate"); // MÃ¡ximo 1% diÃ¡rio
        require(duration >= 86400 && duration <= 30 * 86400, "Invalid duration"); // 1-30 dias
        
        // Verificar se o usuÃ¡rio tem saldo suficiente como garantia
        uint256 balance = giftyCard.getBalance(tokenId);
        require(balance >= amount, "Insufficient collateral");
        
        // Criar o emprÃ©stimo
        loans[tokenId] = Loan({
            amount: amount,
            startTime: block.timestamp,
            interestRate: interestRate,
            duration: duration,
            active: true
        });
        
        // Transferir o valor do emprÃ©stimo para a TBA
        address tba = giftyCard.tokenBoundAccounts(tokenId);
        require(IERC20(stablecoin).transfer(tba, amount), "Transfer failed");
        
        emit LoanCreated(tokenId, amount, interestRate, duration);
    }

    /**
     * @dev Paga um emprÃ©stimo
     * @param tokenId ID do Gift Card
     */
    function repayLoan(uint256 tokenId) external {
        require(giftyCard.ownerOf(tokenId) == msg.sender, "Not token owner");
        require(loans[tokenId].active, "No active loan");
        
        Loan memory loan = loans[tokenId];
        
        // Calcular juros
        uint256 daysElapsed = (block.timestamp - loan.startTime) / 86400;
        if (daysElapsed == 0) daysElapsed = 1; // MÃ­nimo 1 dia
        
        uint256 interest = (loan.amount * loan.interestRate * daysElapsed) / 10000;
        uint256 totalToRepay = loan.amount + interest;
        
        // Transferir o pagamento do emprÃ©stimo da TBA
        address tba = giftyCard.tokenBoundAccounts(tokenId);
        require(IERC20(stablecoin).transferFrom(tba, address(this), totalToRepay), "Transfer failed");
        
        // Encerrar o emprÃ©stimo
        delete loans[tokenId];
        
        emit LoanRepaid(tokenId, loan.amount, interest);
    }

    /**
     * @dev Verifica se um emprÃ©stimo estÃ¡ em default
     * @param tokenId ID do Gift Card
     */
    function checkDefault(uint256 tokenId) external {
        require(loans[tokenId].active, "No active loan");
        
        Loan memory loan = loans[tokenId];
        
        // Verificar se o emprÃ©stimo estÃ¡ vencido
        if (block.timestamp > loan.startTime + loan.duration) {
            // Transferir o saldo da TBA para cobrir o emprÃ©stimo
            address tba = giftyCard.tokenBoundAccounts(tokenId);
            uint256 balance = IERC20(stablecoin).balanceOf(tba);
            
            uint256 daysElapsed = (block.timestamp - loan.startTime) / 86400;
            uint256 interest = (loan.amount * loan.interestRate * daysElapsed) / 10000;
            uint256 totalToRepay = loan.amount + interest;
            
            if (balance >= totalToRepay) {
                require(IERC20(stablecoin).transferFrom(tba, address(this), totalToRepay), "Transfer failed");
                delete loans[tokenId];
                emit LoanRepaid(tokenId, loan.amount, interest);
            } else {
                // Liquidar o collateral
                require(IERC20(stablecoin).transferFrom(tba, address(this), balance), "Transfer failed");
                delete loans[tokenId];
                emit LoanDefaulted(tokenId, loan.amount);
            }
        }
    }

    /**
     * @dev Calcula recompensas pendentes
     */
    function _calculatePendingRewards(uint256 tokenId) internal view returns (uint256) {
        Stake memory stake = stakes[tokenId];
        if (stake.amount == 0) return 0;
        
        // Calcular tempo decorrido em dias
        uint256 timeElapsed = block.timestamp - stake.startTime;
        uint256 daysElapsed = timeElapsed / (24 * 3600);
        
        // Calcular rendimento acumulado
        uint256 totalYield = (stake.amount * dailyYield * daysElapsed) / 10000;
        
        // Subtrair recompensas jÃ¡ creditadas
        return totalYield - stake.rewardDebt;
    }

    /**
     * @dev TransferÃªncia segura de tokens
     */
    function _safeTransfer(address to, uint256 amount) internal {
        require(IERC20(stablecoin).transfer(to, amount), "Transfer failed");
    }

    /**
     * @dev Atualiza a taxa de rendimento diÃ¡rio
     * @param newYield Novo rendimento diÃ¡rio (em basis points)
     */
    function updateDailyYield(uint256 newYield) external onlyOwner {
        require(newYield <= 100, "Yield too high"); // MÃ¡ximo 0.01% diÃ¡rio
        emit YieldUpdated(dailyYield, newYield);
        dailyYield = newYield;
    }

    /**
     * @dev Atualiza a taxa de administraÃ§Ã£o
     * @param newFee Nova taxa de administraÃ§Ã£o (em basis points)
     */
    function updateAdminFee(uint256 newFee) external onlyOwner {
        require(newFee <= 1000, "Fee too high"); // MÃ¡ximo 10%
        emit FeeUpdated(adminFee, newFee);
        adminFee = newFee;
    }
}
