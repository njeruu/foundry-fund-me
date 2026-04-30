// SPDX License-Identifier: MIT

pragma solidity ^0.8.18;

/**
 * - Deploy mocks when we are on a local anvil chain.
 * - Keep track of contract address across different chains.
 */

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    /**
     *  If we are on a local anvil, we deploy mocks.
     *  Otherwise, we'll grab existing addresses from a live network.
     */
    NetworkConfig public activeNetworkConfig;

    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8;

    struct NetworkConfig {
        address priceFeed; // ETH/USD price feed address
    }

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else if (block.chainid == 1) {
            activeNetworkConfig = getMainnetEthConfig();
        } else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        // Returns a configuration for everything we need in Sepolia network - price feed address, etc.

        NetworkConfig memory sepoliaConfig = NetworkConfig({priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306});
        return sepoliaConfig;
    }

    function getMainnetEthConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory ethConfig = NetworkConfig({priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419});
        return ethConfig;
    }

    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        // 1. Deploy mocks - A mock contract is a contract that simulates the behavior of a real contract. In this case, we would deploy a mock price feed contract that returns a fixed price for ETH/USD.
        // 2. Return the mock address

        // For simplicity, we'll just return a hardcoded address here.
        // In a real implementation, you would deploy a mock contract and return its address.

        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        } // If the price feed address is not set, we deploy a new mock price feed contract and return its address.

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig({priceFeed: address(mockPriceFeed)});
        return anvilConfig;
    }
}
