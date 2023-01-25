pragma solidity ^0.8.17;

import "erc721a/contracts/ERC721A.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract MEGA404Fridge is ERC721A, Ownable {
    using Strings for uint256;

    uint256 public constant MAX_SUPPLY = 2500;
    uint256 public constant TEAM_RESERVE = 0;

    uint256 public constant MAX_PUBLIC_MINT = 96;
    uint256 public constant MAX_TIER_ONE_MINT = 1;
    uint256 public constant MAX_TIER_TWO_MINT = 3;
    uint256 public constant MAX_TOKENS_PER_WALLET = 100;

    uint256 public constant PUBLIC_SALE_PRICE = 0.045 ether;
    uint256 public constant TIER_ONE_SALE_PRICE = 0.00 ether;
    uint256 public constant TIER_TWO_SALE_PRICE = 0.035 ether;

    string private baseTokenUri;
    string public placeholderTokenUri;

    bool public isRevealed = false;
    bool public publicSale = false;
    bool public tierOneSale = false;
    bool public tierTwoSale = false;
    bool public pause = true;

    mapping(address => uint256) public walletTokenCount;
    mapping(address => uint256) public totalPublicMint;
    mapping(address => uint256) public totalTierOneMint;
    mapping(address => uint256) public totalTierTwoMint;

    mapping(address => bool) private tierOneList;
    mapping(address => uint256) private tierOneMint;

    mapping(address => bool) private tierTwoList;
    mapping(address => uint256) private tierTwoMint;

    constructor() ERC721A("MEGA 404 Fridge", "MEGA404") {}

    modifier callerIsUser() {
        require(tx.origin == msg.sender, "Cannot be called by a contract");
        _;
    }

    function addToTierOneList(address[] calldata addresses) external onlyOwner {
        for (uint256 i = 0; i < addresses.length; i++) {
            if (!tierOneList[addresses[i]]) {
                tierOneList[addresses[i]] = true;
                tierOneMint[addresses[i]] = 0;
            }
        }
    }

    function isOnTierOneList(address addr) external view returns (bool) {
        return tierOneList[addr];
    }

    function tierOneListAmountAvailable(address addr)
        external
        view
        returns (uint256)
    {
        if (tierOneList[addr]) {
            return MAX_TIER_ONE_MINT - tierOneMint[addr];
        }
        return 0;
    }

    function addToTierTwoList(address[] calldata addresses) external onlyOwner {
        for (uint256 i = 0; i < addresses.length; i++) {
            if (!tierTwoList[addresses[i]]) {
                tierTwoList[addresses[i]] = true;
                tierTwoMint[addresses[i]] = 0;
            }
        }
    }

    function isOnTierTwoList(address addr) external view returns (bool) {
        return tierTwoList[addr];
    }

    function TierTwoListAmountAvailable(address addr)
        external
        view
        returns (uint256)
    {
        if (tierTwoList[addr]) {
            return MAX_TIER_TWO_MINT - tierTwoMint[addr];
        }
        return 0;
    }

    function PublicMint(uint256 _quantity) external payable callerIsUser {
        require(!pause, "Minting is paused.");
        require(publicSale, "Public sale is not Yet Active.");
        require((totalSupply() + _quantity) <= MAX_SUPPLY, "Beyond Max Supply");
        require(
            (totalPublicMint[msg.sender] + _quantity) <= MAX_PUBLIC_MINT,
            "Cannot mint beyond public max mint!"
        );
        require(
            msg.value >= (PUBLIC_SALE_PRICE * _quantity),
            "Ether value sent is not correct"
        );
        require(
            walletTokenCount[msg.sender] + _quantity <= MAX_TOKENS_PER_WALLET,
            "Exceeded max number of tokens per wallet"
        );

        totalPublicMint[msg.sender] += _quantity;
        _safeMint(msg.sender, _quantity);
        walletTokenCount[msg.sender] += _quantity;
    }

    function TierOneMint(uint256 _quantity) external payable callerIsUser {
        require(!pause, "Minting is paused.");
        require(tierOneSale, "Minting is on Pause");
        require(tierOneList[msg.sender] == true, "Not on the list");
        require(
            (totalSupply() + _quantity) <= MAX_SUPPLY,
            "Cannot mint beyond max supply"
        );
        require(
            (totalTierOneMint[msg.sender] + _quantity) <= MAX_TIER_ONE_MINT,
            "Cannot mint beyond whitelist max mint!"
        );
        require(
            msg.value >= (TIER_ONE_SALE_PRICE * _quantity),
            "Ether value sent is not correct"
        );
        require(
            walletTokenCount[msg.sender] + _quantity <= MAX_TOKENS_PER_WALLET,
            "Exceeded max number of tokens per wallet"
        );

        totalTierOneMint[msg.sender] += _quantity;
        _safeMint(msg.sender, _quantity);
        walletTokenCount[msg.sender] += _quantity;
    }

    function TierTwoMint(uint256 _quantity) external payable callerIsUser {
        require(!pause, "Minting is paused.");
        require(tierTwoSale, "Minting is on Pause");
        require(tierTwoList[msg.sender] == true, "Not on the list");
        require(
            (totalSupply() + _quantity) <= MAX_SUPPLY,
            "Cannot mint beyond max supply"
        );
        require(
            (totalTierTwoMint[msg.sender] + _quantity) <= MAX_TIER_TWO_MINT,
            "Cannot mint beyond whitelist max mint!"
        );
        require(
            msg.value >= (TIER_TWO_SALE_PRICE * _quantity),
            "Ether value sent is not correct"
        );
        require(
            walletTokenCount[msg.sender] + _quantity <= MAX_TOKENS_PER_WALLET,
            "Exceeded max number of tokens per wallet"
        );

        totalTierTwoMint[msg.sender] += _quantity;
        _safeMint(msg.sender, _quantity);
        walletTokenCount[msg.sender] += _quantity;
    }

    function reserveTokens(address wallet) public onlyOwner {
        require(!pause, "Minting is paused.");
        require(
            (totalSupply() + TEAM_RESERVE) <= MAX_SUPPLY,
            "Cannot mint beyond max supply"
        );
        _safeMint(wallet, TEAM_RESERVE);
    }

    function _baseURI() internal view virtual override returns (string memory) {
        return baseTokenUri;
    }

    //return uri for certain token
    function tokenURI(uint256 tokenId)
        public
        view
        virtual
        override
        returns (string memory)
    {
        require(
            _exists(tokenId),
            "ERC721Metadata: URI query for nonexistent token"
        );

        uint256 trueId = tokenId + 1;

        if (!isRevealed) {
            return placeholderTokenUri;
        }
        //string memory baseURI = _baseURI();
        return
            bytes(baseTokenUri).length > 0
                ? string(
                    abi.encodePacked(baseTokenUri, trueId.toString(), ".json")
                )
                : "";
    }

    function setTokenUri(string memory _baseTokenUri) external onlyOwner {
        baseTokenUri = _baseTokenUri;
    }

    function setPlaceHolderUri(string memory _placeholderTokenUri)
        external
        onlyOwner
    {
        placeholderTokenUri = _placeholderTokenUri;
    }

    function togglePause() external onlyOwner {
        pause = !pause;
    }

    function toggleTierOneListSale() external onlyOwner {
        tierOneSale = !tierOneSale;
    }

    function toggleTierTwoListSale() external onlyOwner {
        tierTwoSale = !tierTwoSale;
    }

    function togglePublicSale() external onlyOwner {
        publicSale = !publicSale;
    }

    function toggleReveal() external onlyOwner {
        isRevealed = !isRevealed;
    }

    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        payable(msg.sender).transfer(balance);
    }
}