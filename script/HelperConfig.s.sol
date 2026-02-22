// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.19;

// 1. Deploy mocks when we are on a local anvil chain
// 2. Keep track of contract address across different chains by using a config file like Sepolia ETH/USD, Mainnet ETH/USD, Anvil ETH/USD
import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/Mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    NetworkConfig public activeNetworkConfig; // This automatically picks the active config based on the chain we are working on. Either Sepolia or Anvil
    uint8 public constant DECIMAL = 8;
    int256 public constant INITIAL_PRICE = 2000e8;
    struct NetworkConfig {
        address priceFeed;
    }

    constructor() {
        if (block.chainid == 11155111) {
            // if chain is Sepolia the acyive network will be Sepolia, otherwise it will be Anvil
            activeNetworkConfig = getSepoliaETH();
        } else if (block.chainid == 1) {
            activeNetworkConfig = getMainnetETH();
        } else {
            activeNetworkConfig = getorCreateAnvilETH();
        }
    }

    function getSepoliaETH() public pure returns (NetworkConfig memory) {
        // We need priceFeed Address
        NetworkConfig memory SepoliaETH = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306 // Only here we declare hardcoded address because this is the only chain where we have price feed contract deployed.
        });
        return SepoliaETH;
    }

    function getMainnetETH() public pure returns (NetworkConfig memory) {
        // We need priceFeed Address
        NetworkConfig memory MainnetETH = NetworkConfig({
            priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419 // Only here we declare hardcoded address because this is the only chain where we have price feed contract deployed.
        });
        return MainnetETH;
    } // If we want to deploy to another chain just add function same as above function.

    function getorCreateAnvilETH() public returns (NetworkConfig memory) {
        // We need priceFeed Address
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }
        vm.startBroadcast();
        MockV3Aggregator MockpriceFeed = new MockV3Aggregator(
            DECIMAL, // 8
            INITIAL_PRICE // 2000e8
        );
        vm.stopBroadcast();
        NetworkConfig memory AnvilConfig = NetworkConfig({
            priceFeed: address(MockpriceFeed)
        });
        return AnvilConfig;
    }
}
