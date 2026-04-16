const hre = require("hardhat");

async function main() {
  console.log("Deploying GiftyCard MVP...");

  // Deploy GiftyCard
  const GiftyCard = await hre.ethers.getContractFactory("GiftyCard");
  const giftyCard = await GiftyCard.deploy();
  await giftyCard.waitForDeployment();
  const giftyCardAddress = await giftyCard.getAddress();
  console.log("GiftyCard deployed to:", giftyCardAddress);

  // Deploy VoucherNFT
  const VoucherNFT = await hre.ethers.getContractFactory("VoucherNFT");
  const voucherNFT = await VoucherNFT.deploy("Gifty Voucher", "GVCHR");
  await voucherNFT.waitForDeployment();
  const voucherNFTAddress = await voucherNFT.getAddress();
  console.log("VoucherNFT deployed to:", voucherNFTAddress);

  // Deploy TradingPlatform
  const TradingPlatform = await hre.ethers.getContractFactory("TradingPlatform");
  const tradingPlatform = await TradingPlatform.deploy();
  await tradingPlatform.waitForDeployment();
  const tradingPlatformAddress = await tradingPlatform.getAddress();
  console.log("TradingPlatform deployed to:", tradingPlatformAddress);

  console.log("\nDeployment complete!");
  console.log("\nSave these addresses for frontend configuration:");
  console.log("GIFTY_CARD_ADDRESS=", giftyCardAddress);
  console.log("VOUCHER_NFT_ADDRESS=", voucherNFTAddress);
  console.log("TRADING_PLATFORM_ADDRESS=", tradingPlatformAddress);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
