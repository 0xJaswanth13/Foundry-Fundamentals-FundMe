// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.19;
import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("Jaswanth");
    uint256 constant SEND_VALUE = 0.1 ether; // 100000000000000000 #17 0's
    uint256 constant BALANCE = 10 ether;
    // uint256 constant GAS_PRICE = 1; // 1 gwei

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function setUp() external {
        // fundMe = new FundMe();
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, BALANCE);
    }

    function testMinumUSDisFive() public {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwner() public {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionConversion() public {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testFundFailwithoutETH() public {
        vm.expectRevert(); //The next line should Revert
        fundMe.fund{value: 0e18}(); //sends 0 ETH
    }

    function testUpdateFundedDataStructure() public {
        vm.prank(USER); // Transaction is sent by USER
        fundMe.fund{value: SEND_VALUE}(); // 10e18 is the magic numbers so don't use magic numbers. Try to declare in variables.
        uint256 amountFunded = fundMe.getAmountToAddressFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddFunderToArrayofFunders() public funded {
        // vm.prank(USER); // Transaction sent by USER
        // fundMe.fund{value: SEND_VALUE}();
        address funder = fundMe.getFunder(0); // We will funder address from funders array at index 0 and check if it is same as USER address.
        assertEq(funder, USER); // We are testing funder address and USER address are same or not.
    }

    function testOnlyOwnercanWithdraw() public {
        vm.prank(USER);
        vm.expectRevert(); // the next line should Revert. Here it shows USER is not owner so it should Revert. If not reverted then test is failing.
        // Once remove revert function and try if test get's success then it means anyone can withdraw but if it fails then it means only owner can withdraw.
        fundMe.withdraw();
    }

    function testWithdrawwithSingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // Owner balance before withdraw function
        uint256 startingFundMeBalance = address(fundMe).balance; // FundMe contract balance before withdraw function
        //Act
        // uint256 gasStart = gasleft(); // 1000 gas having with us
        // vm.txGasPrice(GAS_PRICE); // To get the gas price of the transaction. It will return the gas price in wei.
        vm.prank(fundMe.getOwner()); // Transaction sent by owner. 200 gas costed
        fundMe.withdraw(); //function to withdraw funds from FundMe contract
        // uint256 gasEnd = gasleft(); // 800 gas left after 200 gas costed.
        // uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        //assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance; // Owner balance after withdraw function
        uint256 endingFundMeBalance = address(fundMe).balance; // FundMe contract balance after withdraw function
        assertEq(endingFundMeBalance, 0); // After withdraw function FundMe contract balance should be 0
        assertEq(
            startingOwnerBalance + startingFundMeBalance,
            endingOwnerBalance
        ); // Owner balance after withdraw function should be equal to starting owner balance + starting FundMe
    }

    function testWithdrawWithMultipleFunders() public funded {
        // Arrange, We just arranges things like who wan't to fund.
        uint160 numberOfFunders = 10;
        // While working on test don't start from 0 index beacuse we have already funded with USER address at index 0 so we will start from index 1
        uint160 startingFunderIndex = 1; // We have already funded with USER address at index 0 so we will start from index 1
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // instead of using vm.prank & vm.deal we can also use hoax function which is combination of both. It will set the msg.sender to the address we want and also give that address some balance.
            hoax(address(i), SEND_VALUE); // here we are giving balance to address(i) and also setting msg.sender to address(i)
            fundMe.fund{value: SEND_VALUE}(); // here we are funding the contract with address(i) and sending SEND_VALUE amount of ETH
            // Here many funder are funding the contract with different addresses and sending same amount of ETH which is SEND_VALUE. So we will have 10 funders in total including USER address at index 0.
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // Owner balance before withdraw function
        uint256 startingFundMeBalance = address(fundMe).balance; // FundMe contract

        //Act
        vm.startPrank(fundMe.getOwner()); // Transaction sent by owner
        fundMe.withdraw(); //function to withdraw funds from FundMe contract
        vm.stopPrank(); // Stop the prank after withdraw function is called

        //assert
        assert(address(fundMe).balance == 0); // After withdraw function FundMe contract balance should be 0. Which means all the funds from FundMe contract should be withdrawn by owner.
        assert(
            startingFundMeBalance + startingOwnerBalance ==
                fundMe.getOwner().balance
        ); // Owner balance after withdraw function should be equal to starting owner balance + starting FundMe balance. Which means owner should receive all the funds from FundMe contract after withdraw function is called.
        // uint256 endingOwnerBalance = fundMe.getOwner().balance; // Owner balance after withdraw function
        // uint256 endingFundMeBalance = address(fundMe).balance; // FundMe contract balance after withdraw function
        // assertEq(endingFundMeBalance, 0); // After withdraw function FundMe contract balance should be 0
    }

    function testWithdrawWithMultipleFundersCheaper() public funded {
        // Arrange, We just arranges things like who wan't to fund.
        uint160 numberOfFunders = 10;
        // While working on test don't start from 0 index beacuse we have already funded with USER address at index 0 so we will start from index 1
        uint160 startingFunderIndex = 1; // We have already funded with USER address at index 0 so we will start from index 1
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // instead of using vm.prank & vm.deal we can also use hoax function which is combination of both. It will set the msg.sender to the address we want and also give that address some balance.
            hoax(address(i), SEND_VALUE); // here we are giving balance to address(i) and also setting msg.sender to address(i)
            fundMe.fund{value: SEND_VALUE}(); // here we are funding the contract with address(i) and sending SEND_VALUE amount of ETH
            // Here many funder are funding the contract with different addresses and sending same amount of ETH which is SEND_VALUE. So we will have 10 funders in total including USER address at index 0.
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // Owner balance before withdraw function
        uint256 startingFundMeBalance = address(fundMe).balance; // FundMe contract

        //Act
        vm.startPrank(fundMe.getOwner()); // Transaction sent by owner
        fundMe.cheaperWithdraw(); //function to withdraw funds from FundMe contract
        vm.stopPrank(); // Stop the prank after withdraw function is called

        //assert
        assert(address(fundMe).balance == 0); // After withdraw function FundMe contract balance should be 0. Which means all the funds from FundMe contract should be withdrawn by owner.
        assert(
            startingFundMeBalance + startingOwnerBalance ==
                fundMe.getOwner().balance
        ); // Owner balance after withdraw function should be equal to starting owner balance + starting FundMe balance. Which means owner should receive all the funds from FundMe contract after withdraw function is called.
        // uint256 endingOwnerBalance = fundMe.getOwner().balance; // Owner balance after withdraw function
        // uint256 endingFundMeBalance = address(fundMe).balance; // FundMe contract balance after withdraw function
        // assertEq(endingFundMeBalance, 0); // After withdraw function FundMe contract balance should be 0
    }
}
