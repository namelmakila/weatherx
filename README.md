
## Overview

WeatherX enables weather data providers to register, submit verified climate observations, and monetize their contributions through a decentralized exchange. Data consumers can purchase access to high-quality weather data with transparent pricing and quality metrics.

## Core Features

### Data Provider Management
- Register as a verified weather data provider
- Build reputation through consistent, quality submissions
- Earn rewards for valuable climate observations
- Track provider statistics and performance metrics

### Weather Data Submission
- Submit comprehensive weather observations with location coordinates
- Include temperature, humidity, wind speed, pressure, and precipitation data
- Automatic timestamp recording for temporal analysis
- Quality scoring system for data validation

### Data Marketplace
- Purchase individual weather data points
- Transparent pricing set by providers
- Access historical weather observations
- Quality-based filtering and discovery

### Provider Reputation System
- Reputation scores based on submission quality and frequency
- Track total submissions and earnings
- Provider ranking for data consumers
- Incentivize accurate and timely weather reporting

## Smart Contract Functions

### Administrative Functions
- Contract initialization with platform fees
- Update platform fee structure
- Emergency pause/unpause functionality
- Withdraw accumulated platform fees

### Provider Functions
- `register-provider`: Join as a weather data provider
- `submit-weather-data`: Record new weather observations
- `set-data-price`: Configure pricing for data access
- `update-provider-info`: Modify provider details
- `withdraw-earnings`: Claim accumulated earnings

### Consumer Functions
- `purchase-data-access`: Buy access to specific weather data
- `get-weather-data`: Retrieve purchased weather observations
- `get-provider-info`: View provider credentials and statistics
- `get-provider-reputation`: Check provider quality scores

### Query Functions
- `get-data-price`: Check pricing for data access
- `get-total-providers`: View total registered providers
- `get-platform-stats`: Access platform-wide metrics
- `has-access`: Verify data access permissions

## Data Structure

### Weather Observation Record
- Data ID (unique identifier)
- Provider principal
- Timestamp (block height)
- Location coordinates (latitude/longitude)
- Temperature (Celsius × 100)
- Humidity (percentage)
- Wind speed (km/h × 10)
- Atmospheric pressure (hPa)
- Precipitation (mm × 10)
- Quality score (0-100)

### Provider Profile
- Registration status
- Reputation score
- Total submissions count
- Total earnings
- Current data price
- Provider metadata

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Price Unit**: microSTX (1 STX = 1,000,000 microSTX)
- **Quality Range**: 0-100 (higher is better)
- **Platform Fee**: Configurable percentage of transactions

## Usage Example

1. **Register as Provider**
   ```clarity
   (contract-call? .weatherx register-provider u500000)
   ```

2. **Submit Weather Data**
   ```clarity
   (contract-call? .weatherx submit-weather-data 
     4532 1823 2150 7800 6500 10125 250 u85)
   ```

3. **Purchase Data Access**
   ```clarity
   (contract-call? .weatherx purchase-data-access u1 'PROVIDER-PRINCIPAL)
   ```

## Project Structure

```
weatherx/
├── contracts/
│   └── weatherx.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Check Contract Syntax
```bash
clarinet check
```

### Run Tests
```bash
clarinet test
```

### Console Testing
```bash
clarinet console
```

## License

MIT License - Open source weather data marketplace
