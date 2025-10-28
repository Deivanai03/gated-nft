const hre = require("hardhat");

async function main() {
  console.log("Deploying GatedNFT contract...");

  const GatedNFT = await hre.ethers.getContractFactory("GatedNFT");
  const gatedNFT = await GatedNFT.deploy();

  await gatedNFT.waitForDeployment();

  console.log("GatedNFT deployed to:", await gatedNFT.getAddress());
  console.log("Contract name:", await gatedNFT.name());
  console.log("Contract symbol:", await gatedNFT.symbol());
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});

