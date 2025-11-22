// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Agreement {
    enum Status { Draft, Active, Completed, Cancelled }

    struct ChangeRequest {
        uint256 agreementId;
        address developer;
        address client;
        string projectName;
        string requestedChange;  // Description of the requested change
        uint256 additionalCost;  // Additional ETH for this change
        uint256 timestamp;
    }

    struct Agreement {
        address client;
        address developer;
        string projectName;
        string docCid;           // main IPFS CID of agreement
        uint256 totalValue;      // Total agreed value
        uint256 escrowBalance;   // Current funds held in escrow
        uint256 startDate;       // Agreement start timestamp
        uint256 endDate;         // Agreement end timestamp
        Status status;
        ChangeRequest[] changes;
    }

    uint256 public nextId;
    mapping(uint256 => Agreement) private agreements;

    bool private locked;
    modifier noReentrant() {
        require(!locked, "reentrant");
        locked = true;
        _;
        locked = false;
    }

    // Events
    event AgreementCreated(
        uint256 indexed id, 
        address indexed client, 
        address indexed developer, 
        string projectName,
        uint256 totalValue,
        uint256 startDate,
        uint256 endDate
    );
    event EscrowDeposited(uint256 indexed id, address from, uint256 amount, uint256 newBalance);
    event ChangeRequested(
        uint256 indexed id, 
        uint256 changeIndex,
        address indexed developer,
        address indexed client,
        string projectName,
        string requestedChange,
        uint256 additionalCost
    );
    event AgreementCompleted(uint256 indexed id, uint256 totalReleased);

    // Create new agreement with automatic escrow deposit
    function createAgreement(
        address _developer,
        string calldata _projectName,
        string calldata _docCid,
        uint256 _totalValue,
        uint256 _startDate,
        uint256 _endDate
    ) external payable returns (uint256) {
        require(_developer != address(0), "Invalid developer");
        require(_developer != msg.sender, "Client and developer must be different");
        require(_totalValue > 0, "Total value must be greater than 0");
        require(msg.value == _totalValue, "Must send exact total value as escrow");
        require(_startDate < _endDate, "Start date must be before end date");
        require(_startDate >= block.timestamp, "Start date must be in the future or now");
        require(bytes(_projectName).length > 0, "Project name required");

        uint256 id = nextId++;
        Agreement storage a = agreements[id];

        a.client = msg.sender;
        a.developer = _developer;
        a.projectName = _projectName;
        a.docCid = _docCid;
        a.totalValue = _totalValue;
        a.escrowBalance = msg.value;  // Deposit escrow immediately
        a.startDate = _startDate;
        a.endDate = _endDate;
        a.status = Status.Active;  // Agreement is active immediately

        emit AgreementCreated(id, msg.sender, _developer, _projectName, _totalValue, _startDate, _endDate);
        emit EscrowDeposited(id, msg.sender, msg.value, a.escrowBalance);
        
        return id;
    }

    // Deposit additional escrow funds (optional - for adding more funds)
    function depositEscrow(uint256 _id) external payable {
        Agreement storage a = agreements[_id];
        require(a.client != address(0), "Agreement does not exist");
        require(msg.value > 0, "Must deposit funds");
        require(a.status == Status.Active, "Agreement must be active");

        a.escrowBalance += msg.value;
        a.totalValue += msg.value;

        emit EscrowDeposited(_id, msg.sender, msg.value, a.escrowBalance);
    }

    // Request project changes with additional cost (client requests and pays after developer approval)
    function requestChange(
        uint256 _id,
        string calldata _requestedChange,
        uint256 _additionalCost
    ) external payable returns (uint256) {
        Agreement storage a = agreements[_id];
        require(a.client != address(0), "Agreement does not exist");
        require(a.status == Status.Active, "Agreement must be active");
        require(msg.sender == a.client, "Only client can request changes");
        require(bytes(_requestedChange).length > 0, "Change description required");
        require(_additionalCost > 0, "Additional cost must be greater than 0");
        require(msg.value == _additionalCost, "Must send exact additional cost");

        // Add the change request
        a.changes.push(
            ChangeRequest({
                agreementId: _id,
                developer: a.developer,
                client: a.client,
                projectName: a.projectName,
                requestedChange: _requestedChange,
                additionalCost: _additionalCost,
                timestamp: block.timestamp
            })
        );

        // Add the additional cost to escrow immediately
        a.escrowBalance += _additionalCost;
        a.totalValue += _additionalCost;
        
        emit EscrowDeposited(_id, msg.sender, _additionalCost, a.escrowBalance);

        uint256 idx = a.changes.length - 1;

        emit ChangeRequested(
            _id, 
            idx, 
            a.developer, 
            a.client, 
            a.projectName, 
            _requestedChange, 
            _additionalCost
        );
        
        return idx;
    }

    // Complete agreement and release all escrow funds to developer
    function completeAgreement(uint256 _id) external noReentrant {
        Agreement storage a = agreements[_id];
        require(msg.sender == a.client, "Only client can complete");
        require(a.status == Status.Active, "Agreement must be active");

        uint256 amount = a.escrowBalance;

        a.escrowBalance = 0;
        a.status = Status.Completed;

        if (amount > 0) {
            (bool sent, ) = a.developer.call{value: amount}("");
            require(sent, "Transfer failed");
        }

        emit AgreementCompleted(_id, amount);
    }

    // View full agreement details
    function getAgreementSummary(uint256 _id) 
        external 
        view 
        returns (
            address client,
            address developer,
            string memory projectName,
            string memory docCid,
            uint256 totalValue,
            uint256 escrowBalance,
            uint256 startDate,
            uint256 endDate,
            Status status,
            uint256 changeCount
        ) 
    {
        Agreement storage a = agreements[_id];
        return (
            a.client,
            a.developer,
            a.projectName,
            a.docCid,
            a.totalValue,
            a.escrowBalance,
            a.startDate,
            a.endDate,
            a.status,
            a.changes.length
        );
    }

    // View single change request with full details
    function getChangeRequest(uint256 _id, uint256 index)
        external
        view
        returns (
            uint256 agreementId,
            address developer,
            address client,
            string memory projectName,
            string memory requestedChange,
            uint256 additionalCost,
            uint256 timestamp
        )
    {
        ChangeRequest storage cr = agreements[_id].changes[index];
        return (
            cr.agreementId,
            cr.developer,
            cr.client,
            cr.projectName,
            cr.requestedChange,
            cr.additionalCost,
            cr.timestamp
        );
    }

    receive() external payable {}
}
