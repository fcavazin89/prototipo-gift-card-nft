// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../../contracts/genealogy/GenealogyRegistry.sol";
import "../../contracts/genealogy/LineageScorer.sol";
import "../../contracts/genealogy/DigitalWill.sol";

/**
 * @dev Foundry deployment script for the Genealogy module
 * Deploy with: forge script scripts/deploy/05_genealogy.s.sol --rpc-url <url> --private-key <key> --broadcast
 */
contract DeployGenealogy is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("Deploying Genealogy Module...");
        console.log("Deployer:", deployer);

        vm.startBroadcast(deployerPrivateKey);

        // Step 1: Deploy LineageScorer (acts as oracle)
        console.log("\n[1/3] Deploying LineageScorer...");
        LineageScorer scorer = new LineageScorer();
        console.log("LineageScorer deployed at:", address(scorer));

        // Step 2: Deploy GenealogyRegistry
        console.log("\n[2/3] Deploying GenealogyRegistry...");
        GenealogyRegistry registry = new GenealogyRegistry(address(scorer));
        console.log("GenealogyRegistry deployed at:", address(registry));

        // Step 3: Deploy DigitalWill
        console.log("\n[3/3] Deploying DigitalWill...");
        DigitalWill digitalWill = new DigitalWill(
            address(scorer),
            365 days,   // Default inactivity period: 1 year
            30 days     // Default contestation period: 30 days
        );
        console.log("DigitalWill deployed at:", address(digitalWill));

        // Step 4: Configure cross-contract references
        console.log("\n[Config] Setting up cross-contract references...");
        registry.setNFTContract(address(0)); // Set after GiftyCard deployment
        scorer.setGenealogyRegistry(address(registry));

        // Step 5: Grant roles
        console.log("[Config] Granting roles...");
        registry.grantRole(registry.LINEAGE_ORACLE_ROLE(), address(scorer));
        scorer.grantRole(scorer.SCORER_ROLE(), address(registry));

        vm.stopBroadcast();

        console.log("\n===========================================");
        console.log("Genealogy Module Deployment Complete!");
        console.log("===========================================");
        console.log("GenealogyRegistry:", address(registry));
        console.log("LineageScorer:", address(scorer));
        console.log("DigitalWill:", address(digitalWill));
        console.log("===========================================");
        console.log("NEXT STEPS:");
        console.log("1. Set NFT contract address: registry.setNFTContract(<GiftyCard>)");
        console.log("2. Grant LINEAGE_ORACLE_ROLE to trusted oracles");
        console.log("3. Configure scoring params if needed");
        console.log("===========================================");
    }
}
