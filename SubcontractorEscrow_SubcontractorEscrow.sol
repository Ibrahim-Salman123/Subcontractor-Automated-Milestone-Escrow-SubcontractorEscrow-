// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title SubcontractorEscrow
 * @notice Protects multi-stage structural project funding with neutral validation mechanics.
 */
contract SubcontractorEscrow {
    address public mainContractor;
    address public subcontractor;
    address public inspector; // Neutral third-party audit agent or engineer

    enum MilestoneStatus { Pending, Approved, Paid }

    struct Milestone {
        string description;
        uint256 paymentAmount;
        MilestoneStatus status;
    }

    Milestone[] public milestones;

    event MilestoneAdded(uint256 indexed id, string description, uint256 amount);
    event MilestoneApproved(uint256 indexed id);
    event MilestonePaid(uint256 indexed id, address indexed to, uint256 amount);

    modifier onlyMainContractor() {
        require(msg.sender == mainContractor, "Only the primary contractor can initiate this operation");
        _;
    }

    modifier onlyInspector() {
        require(msg.sender == inspector, "Only the designated inspection authority can sign off");
        _;
    }

    constructor(address _subcontractor, address _inspector) {
        mainContractor = msg.sender;
        subcontractor = _subcontractor;
        inspector = _inspector;
    }

    /**
     * @notice Creates a new phase milestone and locks the corresponding project funds into the contract.
     */
    function addMilestone(string memory _description, uint256 _amount) external payable onlyMainContractor {
        require(msg.value == _amount, "Transferred value must precisely equal the milestone fund quota");

        milestones.push(Milestone({
            description: _description,
            paymentAmount: _amount,
            status: MilestoneStatus.Pending
        }));

        emit MilestoneAdded(milestones.length - 1, _description, _amount);
    }

    /**
     * @notice Grants structural approval status to a specific milestone upon inspection.
     */
    function approveMilestone(uint256 _milestoneId) external onlyInspector {
        require(milestones[_milestoneId].status == MilestoneStatus.Pending, "Milestone target state is not pending review");

        milestones[_milestoneId].status = MilestoneStatus.Approved;
        emit MilestoneApproved(_milestoneId);
    }

    /**
     * @notice Settles and routes the locked milestone cash directly to the subcontractor.
     */
    function releaseMilestonePayment(uint256 _milestoneId) external {
        Milestone storage m = milestones[_milestoneId];
        require(m.status == MilestoneStatus.Approved, "Milestone validation has not been authorized yet");

        m.status = MilestoneStatus.Paid;
        uint256 amount = m.paymentAmount;
        m.paymentAmount = 0;

        payable(subcontractor).transfer(amount);
        emit MilestonePaid(_milestoneId, subcontractor, amount);
    }

    function getMilestoneCount() external view returns (uint256) {
        return milestones.length;
    }
}