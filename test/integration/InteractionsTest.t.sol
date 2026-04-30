// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundToContract, RemoveFundsFromContract} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_USER_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deploy = new DeployFundMe();
        fundMe = deploy.run();
        vm.deal(USER, STARTING_USER_BALANCE);
    }

    function testUserContractInteractions() public {
        FundToContract fundToContractScript = new FundToContract();
        fundToContractScript.fundToContract(address(fundMe));

        RemoveFundsFromContract removeFundsFromContractScript = new RemoveFundsFromContract();
        removeFundsFromContractScript.withdrawFundsFromContract(address(fundMe));

        assert(address(fundMe).balance == 0);
    }
}
