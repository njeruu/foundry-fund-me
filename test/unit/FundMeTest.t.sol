// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether; // 0.1 ETH
    uint256 constant STARTING_USER_BALANCE = 10 ether; // 10 ETH
    uint256 constant GAS_PRICE = 1; // 1 gwei

    function setUp() external {
        // fundMe = new FundMe();
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_USER_BALANCE); // Sets the balance of USER to 10 ETH. Fake funds for testing.
    }

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        if (block.chainid == 11155111) {
            uint256 version = fundMe.getVersion();
            assertEq(version, 4);
        } else if (block.chainid == 1) {
            uint256 version = fundMe.getVersion();
            assertEq(version, 6);
        }
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert(); // Expects the next line to revert. Throws an error if it doesn't.
        // assert(This Tx should fail if the next line doesn't revert);
        fundMe.fund(); // Sends 0 ETH, which is less than the minimum of 5 USD.
    }

    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER); // The next Tx will be sent from USER instead of the default address (which is the address of this contract).

        fundMe.fund{value: SEND_VALUE}(); // Sends 10 ETH, which is more than the minimum of 5 USD.

        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddsFunderToArrayOfFunders() public {
        // Tests that the funder is added to the array of funders after funding.
        vm.startPrank(USER);
        fundMe.fund{value: SEND_VALUE}();
        vm.stopPrank();

        address funder = fundMe.getFunder(0);
        assertEq(funder, USER); // assertEq checks that the first funder in the array is USER, which means that USER was added to the array of funders after funding.
    }

    modifier funded() {
        // This modifier is used to set up the state of the contract for tests that require the contract to be funded. It sends a funding transaction from USER before executing the rest of the test.
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _; // The rest of the test will be executed after the funding transaction is sent. This allows us to write tests that assume the contract is already funded without having to repeat the funding code in each test.
    }

    function testOnlyOwnerCanWithdraw() public {
        // This function tests that only the owner can withdraw funds from the contract. It tries to withdraw funds from a non-owner address and expects it to revert.
        vm.prank(USER);
        vm.expectRevert(); // Expects the next line to revert. Throws an error if it doesn't.
        fundMe.withdraw(); // Tries to withdraw funds from the contract, but since the caller is not the owner, it should revert.
    }

    function testWithdrawAsSingleFunder() public funded {
        // This function tests that the owner can withdraw funds from the contract when there is only one funder. It checks that the balance of the contract is zero after withdrawal and that the balance of the owner has increased by the amount withdrawn.
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // Gets the balance of the owner before withdrawal.
        uint256 startingContractBalance = address(fundMe).balance; // Gets the balance of the contract before withdrawal.

        // Act
        vm.prank(fundMe.getOwner()); // Funds the next transaction from the owner of the contract.
        fundMe.withdraw(); // Withdraws funds from the contract.

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance; // Gets the balance of the owner after withdrawal.
        uint256 endingContractBalance = address(fundMe).balance; // Gets the balance of the contract after withdrawal.
        assertEq(endingContractBalance, 0); // Checks that the balance of the contract is zero after withdrawal.
        assertEq(startingOwnerBalance + startingContractBalance, endingOwnerBalance); // Checks that the balance of the owner has increased by the amount withdrawn.
    }

    function testWithdrawFromMultipleFunders() public {
        // This function tests that the owner can withdraw funds from the contract when there are multiple funders. It checks that the balance of the contract is zero after withdrawal and that the balance of the owner has increased by the total amount withdrawn.
        // Arrange
        uint160 numberOfFunders = 10; // The number of funders to test with.
        uint160 startingFunderIndex = 1; // The starting index for the funders. We start at 1 because USER is already a funder at index 0.

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // Loops through the number of funders and sends a funding transaction from each funder.
            hoax(address(i), SEND_VALUE); // Sets the next transaction to be sent from the address represented by the current index (cast to an address) with a balance of SEND_VALUE. This allows us to simulate multiple funders without having to create separate addresses for each funder.
            fundMe.fund{value: SEND_VALUE}(); // Sends a funding transaction from the current funder with the value of SEND_VALUE.
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance; // Gets the balance of the owner before withdrawal.
        uint256 startingContractBalance = address(fundMe).balance; // Gets the balance of the contract before withdrawal.

        // Act.
        vm.startPrank(fundMe.getOwner()); // Funds the next transaction from the owner of the contract.
        fundMe.withdraw(); // Withdraws funds from the contract.
        vm.stopPrank();

        // Assert
        assert(address(fundMe).balance == 0); // Checks that the balance of the contract is zero after withdrawal.
        assert(startingContractBalance + startingOwnerBalance == fundMe.getOwner().balance); // Checks that the balance of the owner has increased by the total amount withdrawn.
    }

    function testWithdrawFromMultipleFundersCheaper() public {
        // This function tests that the owner can withdraw funds from the contract when there are multiple funders. It checks that the balance of the contract is zero after withdrawal and that the balance of the owner has increased by the total amount withdrawn.
        // Arrange
        uint160 numberOfFunders = 10; // The number of funders to test with.
        uint160 startingFunderIndex = 1; // The starting index for the funders. We start at 1 because USER is already a funder at index 0.

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // Loops through the number of funders and sends a funding transaction from each funder.
            hoax(address(i), SEND_VALUE); // Sets the next transaction to be sent from the address represented by the current index (cast to an address) with a balance of SEND_VALUE. This allows us to simulate multiple funders without having to create separate addresses for each funder.
            fundMe.fund{value: SEND_VALUE}(); // Sends a funding transaction from the current funder with the value of SEND_VALUE.
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance; // Gets the balance of the owner before withdrawal.
        uint256 startingContractBalance = address(fundMe).balance; // Gets the balance of the contract before withdrawal.

        // Act
        // vm.txGasPrice(GAS_PRICE); // Sets the gas price for the next transaction to GAS_PRICE. This allows us to account for the gas cost of the withdrawal transaction when calculating the expected balance of the owner after withdrawal.
        vm.startPrank(fundMe.getOwner()); // Funds the next transaction from the owner of the contract.
        fundMe.cheaperWithdraw(); // Withdraws funds from the contract.
        vm.stopPrank();

        // Assert
        assert(address(fundMe).balance == 0); // Checks that the balance of the contract is zero after withdrawal.
        assert(startingContractBalance + startingOwnerBalance == fundMe.getOwner().balance); // Checks that the balance of the owner has increased by the total amount withdrawn.
    }
}

/**
 * If you want to use numbers to generate an address, the number can be cast to uint160
 */

/**
 * When writing tests, we should follow the Arrange-Act-Assert pattern:
 *      1. Arrange - Set up the initial state and any necessary variables or contracts.
 *      2. Act - Execute the function or action being tested.
 *      3. Assert - Check that the expected outcome has occurred, such as checking return values, state changes, or emitted events.
 */

/**
 *  Types of tests
 *      1. Unit - Tests a specific part of code.
 *      2. Integration - Tests how code works with its other parts.
 *      3. Forked - Tests code in a simulated real environment.
 *      4. Staging - Tests code in a real environment that is not production.
 */
