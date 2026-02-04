const hre = require("hardhat");

async function main() {
  const TokenVault = await hre.ethers.getContractFactory("TokenVault");
  const tokenVault = await TokenVault.deploy();

  await tokenVault.waitForDeployment();

  console.log("TokenVault deployed to:", await tokenVault.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});

