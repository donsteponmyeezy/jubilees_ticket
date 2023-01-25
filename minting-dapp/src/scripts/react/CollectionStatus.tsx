import React from 'react';
import NftContractType from '../lib/NftContractType';
import CollectionConfig from '../../../../smart-contract/config/CollectionConfig';
import { Web3Provider } from '@ethersproject/providers';
import { BigNumber } from 'ethers';
const ContractAbi = require('../../../../smart-contract/artifacts/contracts/' + CollectionConfig.contractName + '.sol/' + CollectionConfig.contractName + '.json').abi;

interface Props {
  userAddress: string|null;
  totalSupply: number;
  maxSupply: number;
  presaleClaims: BigNumber;
  maxPresaleClaims: BigNumber;
  isPaused: boolean;
  isPresaleMintEnabled: boolean;
  isUserInPresale: boolean;
  isWhitelistMintEnabled: boolean;
  isUserInWhitelist: boolean;
  isPublicSaleEnabled: boolean;
  isSoldOut: boolean;
}

interface State {
}

const defaultState: State = {
};


export default class CollectionStatus extends React.Component<Props, State> {
  constructor(props: Props) {
    super(props);
    this.state = defaultState;
  }
  provider!: Web3Provider;
  contract!: NftContractType;

  private isSaleOpen(): boolean
  {
    return (this.props.isPresaleMintEnabled || this.props.isWhitelistMintEnabled || !this.props.isPaused) && !this.props.isSoldOut;
  }

  

  render() {
    return (
      <>
        <div className="collection-status">
          <div className="user-address">
            <span className="label">Wallet address:</span>
            <span className="address">{this.props.userAddress}</span>
          </div>
          
          <div className="supply">
            <span className="label">Supply</span>
            {this.props.totalSupply}/{this.props.maxSupply}
          </div>

          <div className="current-sale">
            <span className="label">Sale status</span>
            {this.isSaleOpen() ?
              <>
                {'Free Mint'} 
              </>
              :
              'Closed'
            }
          </div>
        </div>
      </>
    );
  }
}
