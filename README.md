
## Overview

EmissNet serves as a trusted data feed for industrial emission metrics, allowing authorized data providers to submit emission readings while maintaining full transparency and auditability. The system tracks multiple emission types including CO2, methane, particulate matter, and other pollutants across different industrial facilities.

## Core Features

- **Multi-Facility Tracking**: Monitor emissions from multiple industrial facilities simultaneously
- **Real-Time Data Submission**: Authorized oracles can submit emission readings with timestamp validation
- **Emission Type Flexibility**: Support for various emission types (CO2, CH4, NOx, PM2.5, PM10, SO2, VOCs)
- **Data Provider Management**: Admin-controlled authorization system for trusted data providers
- **Historical Data Access**: Query emission records by facility, time period, and emission type
- **Threshold Alerts**: Configure and monitor emission thresholds with automated status tracking
- **Facility Registration**: Maintain detailed facility information including location and operational details
- **Data Integrity**: Immutable record-keeping with built-in validation and verification

## Smart Contract Architecture

The EmissNet contract is designed as a single, self-contained Clarity smart contract that manages:

1. **Facility Registry**: Registration and management of industrial facilities
2. **Oracle Management**: Authorization and tracking of data providers
3. **Emission Records**: Timestamped emission data storage and retrieval
4. **Threshold Monitoring**: Alert system for emission limit breaches
5. **Access Control**: Role-based permissions for admin and oracle operations

## Use Cases

- **Environmental Compliance**: Track facility compliance with emission regulations
- **Carbon Credit Systems**: Provide verifiable data for carbon offset programs
- **Public Transparency**: Enable public access to industrial emission records
- **Regulatory Reporting**: Automated submission of emission data to authorities
- **Insurance Verification**: Supply data for environmental liability assessments

## Technical Requirements

- Stacks blockchain node
- Clarinet CLI for development and testing
- Node.js for test execution

## Getting Started

1. Install dependencies:
```bash
npm install
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
npm test
```

## Contract Functions

### Admin Functions
- `initialize-contract`: Set up contract owner
- `register-facility`: Add new industrial facility to registry
- `authorize-oracle`: Grant data submission permissions to providers
- `revoke-oracle`: Remove oracle authorization
- `set-emission-threshold`: Configure alert thresholds for facilities

### Oracle Functions
- `submit-emission-data`: Record emission readings for facilities

### Read-Only Functions
- `get-facility-info`: Retrieve facility details
- `get-emission-record`: Fetch specific emission data entry
- `get-latest-emissions`: Query most recent readings for a facility
- `is-authorized-oracle`: Check oracle authorization status
- `check-threshold-status`: Verify if emissions exceed configured limits

## Data Structure

Emission records include:
- Facility identifier
- Emission type (CO2, CH4, etc.)
- Measurement value and unit
- Timestamp
- Oracle submitter address
- Verification status

## License

MIT License

## Contributing

Contributions are welcome. Please ensure all contracts pass `clarinet check` before submitting pull requests.

## Contact

For questions or support, please open an issue in the project repository.
