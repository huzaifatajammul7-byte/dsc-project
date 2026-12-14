// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20Burnable, ERC20} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title DecentralizedStableCoin
 * @author Educational DSC
 * @notice Collateral-backed algorithmic stablecoin designed to be pegged to USD.
 * @dev Relative stability is maintained via overcollateralization and algorithmic mint/burn.
 *      This contract is governed by the DSCEngine. Only the DSCEngine (owner) can mint.
 *
 * Collateral: Exogenous (crypto)
 * Minting: Algorithmic (via DSCEngine)
 * Relative Stability: Pegged to USD
 *
 * This is an ERC20 implementation of the stablecoin system governed by DSCEngine.
 */
contract DecentralizedStableCoin is ERC20Burnable, Ownable {
    error DecentralizedStableCoin__MustBeMoreThanZero();
    error DecentralizedStableCoin__BurnAmountExceedsBalance();
    error DecentralizedStableCoin__NotZeroAddress();

    constructor(address initialOwner) ERC20("DecentralizedStableCoin", "DSC") Ownable(initialOwner) {}

    /**
     * @notice Burn tokens from the caller.
     * @param _amount The amount of DSC to burn.
     */
    function burn(uint256 _amount) public override onlyOwner {
        uint256 balance = balanceOf(msg.sender);
        if (_amount <= 0) {
            revert DecentralizedStableCoin__MustBeMoreThanZero();
        }
        if (balance < _amount) {
            revert DecentralizedStableCoin__BurnAmountExceedsBalance();
        }
        super.burn(_amount);
    }

    /**
     * @notice Mint new DSC tokens. Only callable by the owner (DSCEngine).
     * @param _to The address to mint to.
     * @param _amount The amount of DSC to mint.
     */
    function mint(address _to, uint256 _amount) external onlyOwner returns (bool) {
        if (_to == address(0)) {
            revert DecentralizedStableCoin__NotZeroAddress();
        }
        if (_amount <= 0) {
            revert DecentralizedStableCoin__MustBeMoreThanZero();
        }
        _mint(_to, _amount);
        return true;
    }
}
