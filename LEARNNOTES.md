## STORAGE OPTIMIZATION

 - ** WE CAN MAKE THE GAS COSTS USED WHEN DEPLOYING A CONTRACT CHEAPER. IT INVLOVES THE USE OF STATE/GLOBAL VARIABLES. **
     - Global variables are stuck in like a big array called Storage.
     - In Storage:
       - Each slot is 32 bytes long, and represents the bytes version of the object.
           - Example, uint256 25 is 0x000...0019, since that's the hex representation.
           - For a "true" boolean, it would be 0x000...001, since that's its hex.
       - For dynamic values(can change in length) eg mappings, arrays, the elements are stored using a hash function.
           - For arrays, a sequential storage spot is taken but for the length of the array
           - For mappings, a sequential storage spot is taken up, but left blank.
       - Constant & immutable variables do not take up space in storage since they are considered part of the core of the contract's bytecode.

## Forge CLI commands

``` shell
$ forge inspect <contractName> storageLayout -> Tells me exact storage layout that contract has.


```

## OTHER NOTES
- A common method to verify if an address variable intended to hold a deployed contract instance has already been populated is: To check if the address variable is == address(0).
- Reason for changing internal data fields from public to private & using specific access functions: To enforce controlled data access & potentially reduce operational costs.
- vm.prank(address) before a call: Simulates an address being `msg.sender` for a single subsequent function call.
- vm.startPrank() applies to all subsequent calls until stopPrank is called.
- makeAddr(string memory label): Generates fresh, deterministic address for use within tests.
- Transaction costs(ETH): gasUsed x gasPrice, then convert Gwei to ETH.

