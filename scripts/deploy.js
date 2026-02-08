async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with", deployer.address);

  const Agreement = await ethers.getContractFactory("Agreement");
  const agreement = await Agreement.deploy();
  await agreement.waitForDeployment?.(); // ethers v6 compatibility check
  // if using ethers v5 (hardhat default older), use await agreement.deployed();

  // print address
  const addr = agreement.getAddress ? await agreement.getAddress() : agreement.address;
  console.log("Agreement Contract deployed to:", addr);
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
