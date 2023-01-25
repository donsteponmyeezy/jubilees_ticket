import { utils, BigNumber } from 'ethers';
import React from 'react';
import NetworkConfigInterface from '../../../../smart-contract/lib/NetworkConfigInterface';

interface Props {
  networkConfig: NetworkConfigInterface;
  maxSupply: number;
  totalSupply: number;
  presaleClaims: BigNumber,
  maxPresaleClaims: BigNumber,
  presaleTokenPrice: BigNumber,
  whitelistTokenPrice: BigNumber,
  publicTokenPrice: BigNumber,
  maxMintAmountPerTx: number;
  isPaused: boolean;
  loading: boolean;
  isPresaleMintEnabled: boolean;
  isUserInPresale: boolean;
  isWhitelistMintEnabled: boolean;
  isUserInWhitelist: boolean;
  isPublicSaleEnabled: boolean;
  publicMintTokens(mintAmount: number): Promise<void>;
  presaleMintTokens(mintAmount: number): Promise<void>;
  whitelistMintTokens(mintAmount: number): Promise<void>;
}

interface State {
  mintAmount: number;
}

const defaultState: State = {
  mintAmount: 1,
};

export default class MintWidget extends React.Component<Props, State> {
  constructor(props: Props) {
    super(props);

    this.state = defaultState;
  }

  private canMint(): boolean {
    return !this.props.isPaused || this.canWhitelistMint();
  }

  private canPresaleMint(): boolean {
    return this.props.isPresaleMintEnabled && this.props.isUserInPresale && (this.props.presaleClaims < this.props.maxPresaleClaims);
  }

  private canWhitelistMint(): boolean {
    return this.props.isWhitelistMintEnabled && this.props.isUserInWhitelist;
  }

  // private incrementMintAmount(): void {
  //   this.setState({
  //     mintAmount: Math.min(this.props.maxMintAmountPerTx, this.state.mintAmount + 1),
  //   });
  // }

  // private decrementMintAmount(): void {
  //   this.setState({
  //     mintAmount: Math.max(1, this.state.mintAmount - 1),
  //   });
  // }

  private async mint(): Promise<void> {
    if (!this.props.isPaused && this.canPresaleMint()) {
      await this.props.presaleMintTokens(this.state.mintAmount);
      return;
    }
    else if(!(this.props.isPublicSaleEnabled)) {
      await this.props.whitelistMintTokens(this.state.mintAmount);
    }
    else 
      await this.props.publicMintTokens(this.state.mintAmount);
  }

  render() {
    return (
      <>
        {this.canPresaleMint() ?
          <div className={`mint-widget ${this.props.loading ? 'animate-pulse saturate-0 pointer-events-none' : ''}`}>
            <div className="preview">
              <img src="/build/images/preview.png" alt="Collection preview" />
            </div>

            <div className="price">
              <strong>Total price:</strong>
               {/* {this.props.utils.formatEther(this.props.publicTokenPrice.mul(this.state.mintAmount))} {this.props.networkConfig.symbol} */}
               {' FREE!'}
            </div>

            <div className="controls">
              {/* <button className="decrease" disabled={this.props.loading} onClick={() => this.decrementMintAmount()}>-</button>
              <span className="mint-amount">{this.state.mintAmount}</span>
              <button className="increase" disabled={this.props.loading} onClick={() => this.incrementMintAmount()}>+</button> */}
              <button className="primary" disabled={this.props.loading} onClick={() => this.mint()}>Mint</button>
            </div>
          </div>
          :
          <div className="cannot-mint">
            <span className="emoji">⏳</span>

            {this.props.isPresaleMintEnabled ? <>You are not included in the list of wallets that receive a <strong>golden ticket.</strong></> 
            : (this.props.presaleClaims >= this.props.maxPresaleClaims) ? <>You've already claimed your ticket!</>
            : <>The claiming process hasn't started yet. Please come back later!</> }<br />
          </div>
        }
      </>
    );
  }
}
