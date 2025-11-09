# Notification Badge Anxiety Amplifier

## Overview

The **Notification Badge Anxiety Amplifier** is a blockchain-based system designed to monitor and track stress levels induced by notification badges—those small red circles with numbers that seem to multiply exponentially when ignored.

This project leverages the Stacks blockchain and Clarity smart contracts to provide transparent, immutable tracking of notification behavior patterns and user engagement metrics.

## Purpose

In the modern digital age, notification badges have become a source of anxiety for many users. This system aims to:

- **Track unread message growth patterns** over time
- **Detect behavioral patterns** like the "I'll check later" spiral
- **Flag critical moments** when users resort to mass-clearing notifications
- **Provide data-driven insights** into notification-induced stress

## Smart Contracts

### 1. unread-message-exponential-growth-tracker

This contract monitors and plots the exponential growth of unread messages, capturing the familiar "I'll check later" spiral that eventually reaches four-digit territory.

**Key Features:**
- Track individual user notification counts
- Record timestamps and growth rates
- Calculate exponential growth patterns
- Maintain historical data for trend analysis
- Generate alerts at critical thresholds

### 2. mark-all-as-read-shame-detector

This contract identifies and flags the moment when users give up and clear all notifications at once—the digital equivalent of admitting defeat.

**Key Features:**
- Detect mass notification clearing events
- Track frequency of "mark all as read" actions
- Calculate shame scores based on clearing behavior
- Maintain user clearing history
- Identify patterns of notification avoidance

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Project Structure

```
Notification-Badge-Anxiety-Amplifier/
├── contracts/
│   ├── unread-message-exponential-growth-tracker.clar
│   └── mark-all-as-read-shame-detector.clar
├── tests/
│   ├── unread-message-exponential-growth-tracker.test.ts
│   └── mark-all-as-read-shame-detector.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v16 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/scottyveronica6-creator/Notification-Badge-Anxiety-Amplifier.git
cd Notification-Badge-Anxiety-Amplifier
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
clarinet test
```

Start local development environment:
```bash
clarinet integrate
```

## Contract Deployment

The contracts can be deployed to Stacks Testnet or Mainnet using Clarinet:

```bash
clarinet deploy --testnet
```

## Use Cases

1. **Personal Analytics**: Track your own notification anxiety patterns
2. **Research Studies**: Analyze notification behavior across populations
3. **App Development**: Integrate insights to design better notification systems
4. **Behavioral Science**: Study digital distraction and attention management

## Data Privacy

All data stored on-chain is public by design. Users should be aware that their notification patterns will be transparently recorded on the blockchain.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Acknowledgments

This project was created to bring awareness to the psychological impact of notification badges in modern digital interfaces. While presented with humor, the underlying issue of notification-induced anxiety is a genuine concern for many users.

## Contact

For questions or feedback, please open an issue on the GitHub repository.

---

**Disclaimer**: This is a proof-of-concept project intended for educational and awareness purposes. It should not be used as a substitute for professional mental health advice or treatment.
