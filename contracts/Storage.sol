// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SimpleStorage {
    string private data;

    event DataSet(address indexed setter, string newData, uint256 timestamp);

    function setData(string calldata _data) external {
        data = _data;
        emit DataSet(msg.sender, _data, block.timestamp);
    }

    function getData() external view returns (string memory) {
        return data;
    }
}
