A multi-stage, milestone-driven industrial project escrow contract built on Ethereum using Solidity. It secures project funding and manages automated payouts through neutral independent inspection workflows.

📌 Overview
The SubcontractorEscrow smart contract provides an institutional framework to manage contractor-subcontractor relationships securely. In heavy industries like software development and construction, subcontractors face high payment risks, such as primary contractors withholding funds in bad faith or experiencing sudden cash crunches. This contract removes non-payment risks completely by requiring project funds to be locked in escrow upfront. The main contractor funds individual project stages in advance, and an independent inspector (or automated oracle) signs off on completion directly on-chain, unlocking the milestone payouts instantly and avoiding lengthy legal delays.

🛠 Features
Upfront Capital Verification: Gives subcontractors absolute financial certainty that milestone funds are fully backed and securely locked on-chain before they begin work.

Independent Inspection Workflows: Restricts payout controls to a neutral, designated third-party supervisor, preventing primary contractors from blocking payments arbitrarily.

Phase-by-Phase Capital Efficiency: Optimizes cash flow by managing project funds in rolling, milestone-based pools rather than requiring full project prepayments.

Built-in Reentrancy Safeguards: Protects locked funds by clearing internal balances to zero before executing external crypto transfers.

📄 Smart Contract Architecture
Data Structures
Milestone (Struct)
Tracks individual compliance cycles:

description: Public text summary outlining the technical requirements for the project stage.

paymentAmount: The volume of funds in Wei locked in escrow for this specific milestone phase.

status: An Enum state machine tracking the phase lifecycle (Pending, Approved, or Paid).

State Variables
mainContractor: The primary developer wallet address responsible for building and funding the milestone configurations.

subcontractor: The counterparty account completing the project work who receives the automated payouts.

inspector: The address of the neutral auditor or engineering expert responsible for checking work quality and signing off on milestones.

milestones: A dynamic array containing all Milestone records created for the project lifecycle.

⚙️ Core Functions
1. addMilestone(string memory _description, uint256 _amount)
Permission: Only mainContractor (Payable)

Description: Creates a new milestone phase. The contractor details the stage requirements, and the contract locks the accompanying payment funds securely into the state storage array.

2. approveMilestone(uint256 _milestoneId)
Permission: Only inspector

Description: Allows the designated auditor to inspect completed work. If the quality meets the project requirements, they sign off on-chain, changing the milestone status from Pending to Approved.

3. releaseMilestonePayment(uint256 _milestoneId)
Permission: Public Execution

Description: Liquidates approved milestone funds. It checks that the milestone status is Approved, updates the state to Paid, flushes the internal balance tracker to zero to block reentrancy, and transfers the reward funds directly to the subcontractor's wallet.

🔔 Events
MilestoneAdded(uint256 indexed id, string description, uint256 amount): Emitted when a new milestone phase is created and funded by the main contractor.

MilestoneApproved(uint256 indexed id): Emitted when the inspector signs off on completion, confirming that the milestone criteria have been met.

MilestonePaid(uint256 indexed id, address indexed to, uint256 amount): Emitted when the escrowed funds are successfully released and sent to the subcontractor's wallet.

🚀 Tech Stack & Setup
Language: Solidity ^0.8.20

Tools: Remix IDE / Hardhat / Foundry

Standard Deploy Instructions: When deploying the contract, input the public wallet addresses for both the _subcontractor and the neutral _inspector. The account executing the deployment is automatically designated as the mainContractor.
