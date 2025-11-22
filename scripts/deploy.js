async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with", deployer.address);

  const SimpleStorage = await ethers.getContractFactory("SimpleStorage");
  console.log("bytecode:", SimpleStorage.bytecode);
  const simpleStorage = await SimpleStorage.deploy();
  await simpleStorage.waitForDeployment?.(); // ethers v6 compatibility check
  // if using ethers v5 (hardhat default older), use await simpleStorage.deployed();

  // print address
  const addr = simpleStorage.getAddress ? await simpleStorage.getAddress() : simpleStorage.address;
  console.log("SimpleStorage deployed to:", addr);
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
