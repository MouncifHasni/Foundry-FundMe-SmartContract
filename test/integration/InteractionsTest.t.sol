// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundme;
    address ponsif = makeAddr("ponsif");
    uint256 constant SEND_VALUE = 5 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundme = deployFundMe.run();
        vm.deal(ponsif, 100 ether);
    }

    function testUserCanFundInteractions() public {
        vm.deal(address(fundme), 100 ether);
        FundFundMe fundFundme = new FundFundMe();
        fundFundme.fundFundMe(address(fundme));

        WithdrawFundMe withdrawFundme = new WithdrawFundMe();
        withdrawFundme.withdrawFundMe(address(fundme));

        assertEq(address(fundme).balance, 0);
    }
}
