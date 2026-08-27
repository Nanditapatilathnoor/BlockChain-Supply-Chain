import hre from "hardhat";
import fs from 'fs';

async function main() {
  const SupplyChain = await hre.ethers.getContractFactory("SupplyChain");
  const supplyChain = await SupplyChain.deploy();

  await supplyChain.waitForDeployment();

  const address = await supplyChain.getAddress();
  console.log("SupplyChain deployed to:", address);

  // Save the contract address
  const contractInfo = {
    address: address
  };
  const frontendAddressPath = '../foodtrace-frontend/src/contracts/address.json';
  fs.writeFileSync(frontendAddressPath, JSON.stringify(contractInfo, null, 2));
  console.log(`Address saved to ${frontendAddressPath}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
