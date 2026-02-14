// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundme;
    address ponsif = makeAddr("ponsif");
    uint256 constant SEND_VALUE = 5 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundme = deployFundMe.run();
        vm.deal(ponsif, 100 ether);
    }

    function testMinUSDisFive() public view {
        assertEq(fundme.MINIMUM_USD(), SEND_VALUE, "not okey");
    }

    function testOwnerisTheSender() public view {
        assertEq(fundme.getOwner(), msg.sender, "sender is not owner");
    }

    function testPriceFeedVersion() public view {
        assertEq(fundme.getVersion(), 4, "not true");
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        fundme.fund();
    }

    function testFundUpdateDataStructure() public {
        vm.prank(ponsif);
        fundme.fund{value: SEND_VALUE}();
        uint256 _amountfunded = fundme.getAddressToAmountFunded(ponsif);
        assertEq(_amountfunded, SEND_VALUE);
    }

    modifier funded() {
        vm.prank(ponsif);
        fundme.fund{value: SEND_VALUE}();
        _;
    }

    function testOnlyOwnlerCanWithdraw() public funded {
        vm.prank(ponsif);
        vm.expectRevert();
        fundme.withdraw();
    }

    function testOwnerWidthrawSingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundme.getOwner().balance;
        uint256 startingFundMeBalance = address(fundme).balance;

        //Act
        vm.prank(fundme.getOwner());
        fundme.withdraw();

        //Assert
        uint256 expectedOwnerBalance = startingFundMeBalance +
            startingOwnerBalance;
        uint256 finaleFundMeBalance = address(fundme).balance;

        assertEq(fundme.getOwner().balance, expectedOwnerBalance);
        assertEq(finaleFundMeBalance, 0);
    }

    function testOwnerWidthrawFromMultipleFunders() public funded {
        //Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), 100e18);
            fundme.fund{value: SEND_VALUE}();
        }

        uint256 startingFundMeBalance = address(fundme).balance;
        uint256 startingOwnerBalance = fundme.getOwner().balance;

        //Act
        vm.prank(fundme.getOwner());
        fundme.withdraw(); // spend gas

        //assert
        uint256 expectedOwnerBalance = startingOwnerBalance +
            startingFundMeBalance;
        uint256 finaleFundMeBalance = address(fundme).balance;
        assertEq(fundme.getOwner().balance, expectedOwnerBalance);
        assertEq(finaleFundMeBalance, 0);
    }

    function testOwnerCheaperWidthrawFromMultipleFunders() public funded {
        //Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), 100e18);
            fundme.fund{value: SEND_VALUE}();
        }

        uint256 startingFundMeBalance = address(fundme).balance;
        uint256 startingOwnerBalance = fundme.getOwner().balance;

        //Act
        vm.prank(fundme.getOwner());
        fundme.cheaperWithdraw(); // spend gas

        //assert
        uint256 expectedOwnerBalance = startingOwnerBalance +
            startingFundMeBalance;
        uint256 finaleFundMeBalance = address(fundme).balance;
        assertEq(fundme.getOwner().balance, expectedOwnerBalance);
        assertEq(finaleFundMeBalance, 0);
    }
}
