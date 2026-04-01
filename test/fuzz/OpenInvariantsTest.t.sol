// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { Test, console } from "forge-std/Test.sol";
import { StdInvariant } from "forge-std/StdInvariant.sol";
import { DeployDSC } from "../../script/DeployDSC.s.sol";
import { DSCEngine } from "../../src/DSCEngine.sol";
import { DecentralizedStableCoin } from "../../src/DecentralizedStableCoin.sol";
import { HelperConfig } from "../../script/HelperConfig.s.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract OpenInvariantsTest is StdInvariant, Test {
    DeployDSC deployer;
    DSCEngine dsce;
    DecentralizedStableCoin dsc;
    HelperConfig config;

    address weth;
    address wbtc;

    function setUp() external {
        deployer = new DeployDSC();
        (dsc, dsce, config) = deployer.run();
        (,, weth, wbtc,) = config.activeNetworkConfig();

        // Open testing: point the fuzzer directly at DSCEngine.
        // It will call any public function with random inputs.
        // Most calls will revert (random token addresses, zero amounts, etc.)
        // because fail_on_revert = false in foundry.toml those reverts are ignored.
        targetContract(address(dsce));
    }

    ///////////////////////////////////////////////////////////////////////////
    //                             Invariants                                //
    ///////////////////////////////////////////////////////////////////////////

    /**
     * @notice The total USD value of all collateral held by the protocol
     *         must always be >= the total supply of DSC outstanding.
     *
     * If this ever breaks it means the protocol is under-collateralised
     * — DSC holders cannot be made whole.
     */
    function invariant_protocolMustHaveMoreValueThanTotalSupply() public view {
        uint256 totalSupply = dsc.totalSupply();

        uint256 totalWethDeposited = IERC20(weth).balanceOf(address(dsce));
        uint256 totalWbtcDeposited = IERC20(wbtc).balanceOf(address(dsce));

        uint256 wethValue = dsce.getUsdValue(weth, totalWethDeposited);
        uint256 wbtcValue = dsce.getUsdValue(wbtc, totalWbtcDeposited);

        console.log("Weth Value:   ", wethValue);
        console.log("Wbtc Value:   ", wbtcValue);
        console.log("Total Supply: ", totalSupply);

        // >= not > because both can be zero before any user interacts
        assert(wethValue + wbtcValue >= totalSupply);
    }

    /**
     * @notice All getter / view functions must never revert.
     *
     * A reverting view function means the state is corrupt or a
     * calculation overflows — both are bugs even if no money is lost.
     */
    function invariant_gettersShouldNeverRevert() public view {
        dsce.getCollateralTokens();
        dsce.getUsdValue(weth, 1e18);
        dsce.getUsdValue(wbtc, 1e18);
        dsce.getTokenAmountFromUsd(weth, 1e18);
        dsce.getTokenAmountFromUsd(wbtc, 1e18);
    }
}
