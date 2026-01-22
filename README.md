# Inbox-Zero-Delusional-Tracker

## Overview

The Inbox-Zero-Delusional-Tracker is a blockchain-based system designed to track and analyze email management behaviors, specifically focusing on the gap between aspirational email organization practices and actual usage patterns. This smart contract system records metrics around email management procrastination and avoidance behaviors.

## Purpose

This project aims to provide transparent, immutable tracking of email management habits, helping users understand the reality of their inbox management strategies versus their intentions. By leveraging blockchain technology, it creates an honest record of email organization patterns.

## Core Features

### 1. Unsubscribe Procrastination Tracking
Measures the tendency to scroll and delete emails versus actually clicking the unsubscribe button. This metric helps identify procrastination patterns in email management.

### 2. Search Behavior Analysis
Tracks reliance on email search functionality as an alternative to proper folder organization, revealing how users avoid systematic email filing systems.

## Smart Contracts

### unsubscribe-procrastination-index
This contract measures scroll-and-delete speed versus actually clicking unsubscribe links. It tracks:
- Number of emails deleted without unsubscribing
- Number of emails properly unsubscribed from
- Time metrics for both actions
- User-specific procrastination scores

### search-instead-of-filing-frequency
This contract logs reliance on search bar functionality to avoid folder organization. It monitors:
- Search query frequency
- Folder usage statistics
- Ratio of search vs. organized retrieval
- Filing avoidance patterns

## Technology Stack

- **Blockchain Platform**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Project Structure

```
Inbox-Zero-Delusional-Tracker/
├── contracts/              # Smart contract files
├── tests/                  # Contract test files
├── settings/               # Network configuration
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml          # Project configuration
├── package.json           # Dependencies
└── README.md              # This file
```

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Inbox-Zero-Delusional-Tracker
```

2. Install dependencies:
```bash
npm install
```

### Development

1. Check contract syntax:
```bash
clarinet check
```

2. Run tests:
```bash
npm test
```

3. Start local development environment:
```bash
clarinet integrate
```

## Contract Interactions

### Recording Unsubscribe Events
Users can record when they delete emails without unsubscribing or when they actually unsubscribe from mailing lists.

### Tracking Search Patterns
The system monitors email search behavior and compares it against folder organization usage.

## Use Cases

- **Personal Productivity**: Track your own email management patterns
- **Team Analytics**: Understand organizational email behavior
- **Habit Formation**: Use data to improve email organization practices
- **Behavioral Research**: Study email management procrastination patterns

## Security Considerations

- All data is recorded on-chain with transparency
- User privacy is maintained through address-based identification
- No email content is stored, only behavioral metrics

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Submit a pull request with clear descriptions

## License

MIT License - See LICENSE file for details

## Acknowledgments

Records aspirational email organization vs. 'Mark All Read' clicks - bringing transparency to inbox management delusions.
