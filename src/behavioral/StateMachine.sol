// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/// @title State Machine Pattern
/// @notice Controla el ciclo de vida del contrato con estados definidos
contract CrowdfundingCampaign {
    // Definir los estados posibles
    enum State {
        Inactive,
        Fundraising,
        Successful,
        Failed,
        Closed
    }

    // Estado actual
    State public currentState;

    // Parametros de la campana
    address public owner;
    uint256 public fundingGoal;
    uint256 public deadline;
    uint256 public totalFundsRaised;

    // Contribuciones de cada participante
    mapping(address => uint256) public contributions;

    event StateChanged(State indexed previousState, State indexed newState);
    event ContributionReceived(address indexed contributor, uint256 amount);
    event FundsWithdrawn(address indexed recipient, uint256 amount);
    event RefundIssued(address indexed contributor, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    modifier inState(State expectedState) {
        require(currentState == expectedState, "Invalid state for this operation");
        _;
    }

    constructor(uint256 _fundingGoal, uint256 _durationInDays) {
        require(_fundingGoal > 0, "Funding goal must be greater than 0");
        require(_durationInDays > 0, "Duration must be greater than 0");

        owner = msg.sender;
        fundingGoal = _fundingGoal;
        deadline = block.timestamp + (_durationInDays * 1 days);
        currentState = State.Inactive;
    }

    /// @notice Cambiar de estado con validacion
    function _transitionTo(State newState) private {
        State previousState = currentState;
        currentState = newState;
        emit StateChanged(previousState, newState);
    }

    /// @notice Iniciar la campana de recaudacion (Inactive -> Fundraising)
    function startCampaign() external onlyOwner inState(State.Inactive) {
        _transitionTo(State.Fundraising);
    }

    /// @notice Contribuir a la campana (solo en estado Fundraising)
    function contribute() external payable inState(State.Fundraising) {
        require(block.timestamp < deadline, "Campaign deadline has passed");
        require(msg.value > 0, "Contribution must be greater than 0");

        contributions[msg.sender] += msg.value;
        totalFundsRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value);
    }

    /// @notice Finalizar la campana y determinar el resultado
    function finalizeCampaign() external {
        require(
            currentState == State.Fundraising,
            "Campaign must be in Fundraising state"
        );
        require(block.timestamp >= deadline, "Deadline has not been reached yet");

        if (totalFundsRaised >= fundingGoal) {
            _transitionTo(State.Successful);
        } else {
            _transitionTo(State.Failed);
        }
    }

    /// @notice Retirar fondos si la campana fue exitosa (solo owner, estado Successful)
    function withdrawFunds() external onlyOwner inState(State.Successful) {
        uint256 amount = address(this).balance;
        require(amount > 0, "No funds to withdraw");

        _transitionTo(State.Closed);

        (bool success, ) = owner.call{value: amount}("");
        require(success, "Transfer failed");

        emit FundsWithdrawn(owner, amount);
    }

    /// @notice Solicitar reembolso si la campana fallo (estado Failed)
    function requestRefund() external inState(State.Failed) {
        uint256 contributionAmount = contributions[msg.sender];
        require(contributionAmount > 0, "No contributions to refund");

        contributions[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: contributionAmount}("");
        require(success, "Refund failed");

        emit RefundIssued(msg.sender, contributionAmount);
    }

    /// @notice Cerrar campana fallida despues de que todos hayan reclamado reembolsos
    function closeFailedCampaign() external onlyOwner inState(State.Failed) {
        require(address(this).balance == 0, "Refunds still pending");
        _transitionTo(State.Closed);
    }

    /// @notice Verificar si la campana ha terminado
    function hasDeadlinePassed() external view returns (bool) {
        return block.timestamp >= deadline;
    }

    /// @notice Obtener el tiempo restante
    function getTimeRemaining() external view returns (uint256) {
        if (block.timestamp >= deadline) {
            return 0;
        }
        return deadline - block.timestamp;
    }

    /// @notice Obtener el progreso de la campana
    function getProgress() external view returns (uint256 raised, uint256 goal, uint256 percentage) {
        raised = totalFundsRaised;
        goal = fundingGoal;
        percentage = (totalFundsRaised * 100) / fundingGoal;
    }
}
