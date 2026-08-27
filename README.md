# FoodTrace

FoodTrace is a blockchain-based food supply chain tracking system with an AI component for analyzing the collected supply chain data.

The main idea of the project is to keep track of a food product from the farmer to the retailer and maintain the records of each stage. Blockchain is used to store important records so that the information can be verified and cannot be easily modified later.

## Project Flow

```text
Farmer
   |
   v
Inspector
   |
   v
Warehouse
   |
   v
Transport
   |
   v
Retailer
   |
   v
Consumer
```

At each stage, relevant information about the food batch is recorded. The consumer can use the batch information/QR code to check the recorded details.

## Features

* Register a new food batch
* Store farmer and product details
* Add inspection information
* Record warehouse details
* Record transportation details
* Store temperature and humidity information
* Store location information
* Add retailer details
* Retrieve the history of a food batch
* Verify batch information using blockchain
* Generate Trust Score and Carbon Score
* Use AI-based analysis for the available supply chain data
* Provide a final safety-related result based on the analysis

## Technologies Used

### Blockchain

* Solidity
* Ethereum
* Hardhat
* Ganache
* Web3.js / Ethers.js

### Frontend

* React.js
* JavaScript
* HTML
* CSS

### AI

* Python
* Machine Learning

### Other Technologies

* IPFS / Firebase
* Geolocation API
* QR Code

## How Blockchain is Used

The project uses a Solidity smart contract to maintain the food batch information.

Instead of keeping the complete history only in a normal database, important supply chain events are recorded through blockchain transactions. This makes it possible to verify when and by whom the information was added.

The smart contract handles the different stages of the supply chain and provides functions to add and retrieve batch information.

The main contract is:

```text
contracts/SupplyChain.sol
```

## Supply Chain Process

### 1. Farmer

The farmer registers a food batch by providing the required product and batch information.

### 2. Inspector

The inspector adds the inspection details of the batch.

### 3. Warehouse

Warehouse-related information is added when the product is stored.

### 4. Transport

Transportation information is recorded along with available environmental and location data such as temperature, humidity and GPS information.

### 5. Retailer

The retailer records the arrival or retail information of the batch.

### 6. Consumer

The consumer can check the batch details and trace its recorded journey through the supply chain.

## AI Component

The AI part is used to analyze the information collected during the supply chain process.

The analysis uses available parameters such as:

```text
Temperature
Humidity
Location
Inspection Information
Product Information
Supply Chain History
```

The analysis is used to generate values such as Trust Score and Carbon Score and to provide a safety-related result.

The blockchain and AI parts have different purposes in the project. Blockchain is used for storing and verifying the supply chain records, while AI is used to analyze the collected data.

## Smart Contract

The main smart contract is:

```text
SupplyChain.sol
```

It contains the functions required to manage the food batch throughout its lifecycle.

Some of the operations include:

```text
Register Batch
Add Inspection
Add Warehouse Record
Add Transport Record
Add Retailer Record
Get Batch History
Verify Batch
```

## Project Structure

```text
FoodTrace/
│
├── contracts/
│   └── SupplyChain.sol
│
├── artifacts/
│   └── contracts/
│       └── SupplyChain.sol/
│           ├── SupplyChain.json
│           └── SupplyChain.dbg.json
│
├── cache/
│   └── solidity-files-cache.json
│
├── contractAddress.json
├── hardhat.config.js
├── package.json
├── package-lock.json
└── README.md
```

## Running the Blockchain Part

Clone the repository:

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd FoodTrace
```

Install the required packages:

```bash
npm install
```

Compile the smart contract:

```bash
npx hardhat compile
```

Start Ganache and use the configured local blockchain network.

Deploy the contract using the project's deployment configuration.

After deployment, the deployed contract address is stored in:

```text
contractAddress.json
```

## Testing

To compile the contract:

```bash
npx hardhat compile
```

If test files are included in the project, they can be executed using:

```bash
npx hardhat test
```

## Why Blockchain?

A food supply chain involves multiple parties, and each party may add or update information about the product.

Using blockchain helps maintain a common record of these transactions. Once a record is added to the blockchain, it can be verified later without depending entirely on one party's database.

This is useful for checking the history of a food batch and improving traceability.

## Future Improvements

* Connect real IoT sensors for automatic temperature and humidity collection
* Deploy the smart contract on a public test network
* Improve the AI model with a larger dataset
* Add real-time alerts for abnormal conditions
* Develop a mobile application
* Improve the consumer-side QR tracking interface

## Project Status

This project was developed as an academic project to demonstrate the use of blockchain and AI in food supply chain tracking.

