import CollectionConfigInterface from '../lib/CollectionConfigInterface';
import * as Networks from '../lib/Networks';
import * as Marketplaces from '../lib/Marketplaces';
import whitelistAddresses from './whitelist.json';
import presaleAddresses from './presale.json';

const CollectionConfig: CollectionConfigInterface = {
  testnet: Networks.ethereumTestnet,
  mainnet: Networks.ethereumMainnet,
  // The contract name can be updated using the following command:
  // yarn rename-contract NEW_CONTRACT_NAME
  // Please DO NOT change it manually!
  contractName: 'GoldenTicket',
  tokenName: "GoldenTicket Ticket",
  tokenSymbol: 'JUBI',
  hiddenMetadataUri: 'ipfs://QmXrs6zcagfkd9CzsL8LNazmeWYzvojXLFUNz8HzqZ6x85/hidden.json',
  maxSupply: 500,
  preSale: {
    price: 0.00,
    maxMintAmountPerTx: 1,
  },
  whitelistSale: {
    price: 0.00,
    maxMintAmountPerTx: 1,
  },
  publicSale: {
    price: 0.00,
    maxMintAmountPerTx: 1,
  },
  contractAddress: "0x16a9002F97c0B9838126a68709B2fD468bE0C57A",
  marketplaceIdentifier: 'jubilees-golden-ticket',
  marketplaceConfig: Marketplaces.openSea,
  whitelistAddresses,
  presaleAddresses,
  endpoint: "0x66A71Dcef29A0fFBDBE3c6a460a3B5BC225Cd675",
  startId: 101
};

export default CollectionConfig;
