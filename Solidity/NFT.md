# **✅ NFT作成〜流通までのプロセス完全版**

  

## **1. デジタルデータを用意**

- 画像（JPG, PNG, GIF）、音楽（MP3, WAV）、動画（MP4）、3Dモデル（GLTF, FBX）など
    
- **注意**：サイズが大きいとオンチェーン保存は非効率 → オフチェーン保存が基本
    

---

## **2. 分散型ストレージにアップロード**

  

### **推奨：IPFS / Arweave**

- **サービス例**
    
    - [Pinata](https://pinata.cloud/)
        
    - [NFT.storage](https://nft.storage/)（無料）
        
    - [Arweave](https://www.arweave.org/)（永続保存）
        
    
- アップロードすると **URI** が返される
    
    例：ipfs://Qmabc123.../art.png
    

---

## **3. メタデータを作成**

  

NFTは **メタデータ(JSON形式)** にデジタルデータの場所を記録します。

```
{
  "name": "My First NFT",
  "description": "これは私の初めてのNFTです",
  "image": "ipfs://Qmabc123.../art.png",
  "attributes": [
    {"trait_type": "Color", "value": "Blue"},
    {"trait_type": "Rarity", "value": "Rare"}
  ]
}
```

このJSON自体もIPFS/Arweaveにアップロードし、URIを取得。

例：ipfs://Qmxyz789.../metadata.json

---

## **4. スマートコントラクトをデプロイ**

  

### **最小ERC-721例（OpenZeppelin利用）**

```
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MyNFT is ERC721URIStorage, Ownable {
    uint256 private _tokenIds;

    constructor() ERC721("MyNFT", "MNFT") {}

    function mintNFT(address recipient, string memory tokenURI)
        public
        onlyOwner
        returns (uint256)
    {
        _tokenIds += 1;
        uint256 newItemId = _tokenIds;
        _mint(recipient, newItemId);
        _setTokenURI(newItemId, tokenURI);
        return newItemId;
    }
}
```

### **Hardhatでの流れ**

```
npx hardhat compile
npx hardhat run scripts/deploy.js --network sepolia
```

scripts/deploy.js（例）

```
async function main() {
  const MyNFT = await ethers.getContractFactory("MyNFT");
  const nft = await MyNFT.deploy();
  await nft.deployed();
  console.log("Deployed at:", nft.address);
}
```

---

## **5. NFTをミント**

  

コントラクトの mintNFT を呼び出して、データを紐付けます。

```
const tx = await nft.mintNFT(
  "0xあなたのウォレットアドレス",
  "ipfs://Qmxyz789.../metadata.json"
);
await tx.wait();
```

---

## **6. マーケットプレイスで表示**

- OpenSeaなどのマーケットプレイスは、自動的にコントラクトをスキャンしてNFTを表示します
    
- contract address を入力するとコレクションが表示されます
    
- **EIP-2981（ロイヤリティ標準）** を導入すれば、二次流通時にも収益を得られる
    

---

## **7. 流通・活用**

- マーケットプレイスで販売（オークション/固定価格）
    
- イベントチケット・会員証・修了証として配布
    
- DiscordやWebサービスと連携し「保有者だけが入れる空間」を構築
    

---

# **🚀 まとめ**

1. デジタルデータを作成
    
2. IPFS/Arweaveに保存し、URIを取得
    
3. JSONメタデータを作成し、再びIPFSへ
    
4. NFTコントラクトをデプロイ
    
5. mintでメタデータURIを紐付け
    
6. OpenSeaなどで流通開始
    

  

👉 **NFTは「所有権の証明書」、実データはIPFS/Arweaveに保存**が基本です。

---

ご希望なら、このプロセスを **「絵画作品を作ってOpenSeaで販売するケース」** や **「チケットNFTを配布するケース」** に合わせて、コード込みの手順をシナリオ化しましょうか？