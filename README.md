
## 🎯 Project Overview

CraftDAO is a decentralized platform that supports authentic craftsmanship by connecting artisans with buyers through blockchain verification. The platform ensures the authenticity and provenance of handcrafted items while building a trusted network of verified artisans.

## 🔧 Core Features

### Artisan Registration
- **Decentralized Registration**: Artisans can register their profiles with biographical information, location, and specialties
- **Specialty Categories**: Support for 8 craft categories including pottery, woodwork, textile, metalwork, jewelry, leatherwork, glasswork, and others
- **Reputation System**: Built-in reputation scoring system based on verified crafts and community feedback

### Craft Verification
- **Multi-Verifier System**: Crafts require multiple verifications (3+) to achieve verified status
- **Authenticity Scoring**: Each verification includes an authenticity score (1-100) and detailed comments
- **Blockchain Immutability**: All verifications are permanently recorded on the blockchain

### Economic Incentives
- **Registration Fee**: 1 STX to register as an artisan
- **Listing Fee**: 0.1 STX to list a craft item
- **Verification Fee**: 0.5 STX to provide craft verification
- **Platform Treasury**: Fees collected to support platform development and operations

## 🏗️ Smart Contract Architecture

### Data Structures

#### Artisans
- Unique artisan ID and owner principal
- Name, bio, location, and specialties
- Reputation score and craft statistics
- Registration block and verification status

#### Crafts
- Detailed craft information (name, description, materials, techniques)
- Category classification and pricing
- Creation timestamp and verification status
- Verification count tracking

#### Verifications
- Verifier identity and authenticity scoring
- Detailed comments and verification timestamp
- Link to verified craft item

### Key Functions

#### Public Functions
- `register-artisan`: Register as a new artisan on the platform
- `add-craft`: List a new craft item for verification
- `verify-craft`: Verify the authenticity of a craft item
- `approve-artisan`: Admin function to approve artisan registrations
- `add-verifier`: Admin function to add qualified verifiers

#### Read-Only Functions
- `get-artisan`: Retrieve artisan information by ID
- `get-artisan-by-principal`: Find artisan by wallet address
- `get-craft`: Retrieve craft details by ID
- `get-verification`: Get verification details
- `get-platform-stats`: View platform statistics
- `is-registered-artisan`: Check registration status

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd CraftDAO
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

### Deployment

1. Configure your deployment settings in `Clarinet.toml`
2. Deploy to testnet:
```bash
clarinet integrate
```

## 📋 Usage Examples

### Register as an Artisan
```clarity
(contract-call? .craft-dao register-artisan 
  u"Master Potter Jane" 
  u"20 years of experience in traditional pottery techniques" 
  u"Santa Fe, New Mexico" 
  (list u1 u3))  ;; Pottery and Textile specialties
```

### Add a Craft Item
```clarity
(contract-call? .craft-dao add-craft
  u"Handwoven Navajo Blanket"
  u"Traditional Navajo blanket using ancestral weaving techniques"
  u3  ;; Textile category
  u"100% wool, natural dyes"
  u"Traditional loom weaving"
  u1698796800  ;; Creation timestamp
  u50000000)   ;; Price in microSTX
```

### Verify a Craft
```clarity
(contract-call? .craft-dao verify-craft
  u1  ;; Craft ID
  u95 ;; Authenticity score (1-100)
  u"Exceptional craftsmanship with authentic materials and techniques")
```

## 📊 Platform Statistics

The contract tracks important metrics:
- Total registered artisans
- Total craft items listed
- Total verified crafts
- Platform treasury balance

Access these via the `get-platform-stats` function.

## 🛡️ Security Features

- **Access Control**: Admin functions restricted to contract owner
- **Input Validation**: Comprehensive parameter validation for all functions
- **Fee-Based Operations**: Economic barriers to prevent spam
- **Immutable Records**: All data permanently stored on blockchain

## 🎨 Craft Categories

1. **Pottery** - Traditional and contemporary ceramic arts
2. **Woodwork** - Furniture, sculptures, and wooden artifacts
3. **Textile** - Weaving, embroidery, and fabric arts
4. **Metalwork** - Blacksmithing, jewelry, and metal sculptures
5. **Jewelry** - Handcrafted accessories and ornaments
6. **Leatherwork** - Bags, clothing, and leather goods
7. **Glasswork** - Blown glass, stained glass, and glass art
8. **Other** - Miscellaneous traditional crafts

## 📈 Future Enhancements

- NFT integration for craft authenticity certificates
- Marketplace functionality for direct sales
- Advanced reputation algorithms
- Mobile application interface
- Multi-language support
- Integration with existing artisan marketplaces

## 🤝 Contributing

We welcome contributions from the community! Please read our contributing guidelines and submit pull requests for any improvements.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For questions and support, please open an issue on our GitHub repository or contact the development team.

---

**CraftDAO** - Supporting authentic craftsmanship through blockchain verification 🏺✨