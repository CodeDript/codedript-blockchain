async function main() {
  const [signer] = await ethers.getSigners(); // local node signer
  console.log("Using signer:", signer.address);

  // replace with the deployed address from the deploy step
  const deployedAddress = process.env.LOCAL_CONTRACT_ADDRESS || "PASTE_LOCAL_ADDRESS_HERE";

  const SimpleStorage = await ethers.getContractFactory("SimpleStorage");
  const simple = await SimpleStorage.attach(deployedAddress);

  // set data
  const tx = await simple.connect(signer).setData("hello from hardhat local");
  console.log("setData tx hash:", tx.hash);
  await tx.wait();
  console.log("setData confirmed");

  // get data
  const stored = await simple.getData();
  console.log("stored data:", stored);
}

main()
  .then(() => process.exit(0))
  .catch((err) => { console.error(err); process.exit(1); });
