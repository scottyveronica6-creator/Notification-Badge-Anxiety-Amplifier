## Overview

This pull request introduces two smart contracts designed to monitor and track notification badge behavior patterns on the Stacks blockchain. These contracts provide transparent, immutable tracking of notification-induced anxiety metrics.

## Changes

### New Contracts

#### 1. unread-message-exponential-growth-tracker.clar (312 lines)

A comprehensive tracking system that monitors the exponential growth of unread messages.

**Features:**
- **User Notification Tracking**: Records current count, peak count, timestamps, and total updates
- **Historical Growth Records**: Maintains detailed history with growth rates and alert levels
- **Growth Rate Calculations**: Automatically calculates percentage growth between updates
- **Alert Level System**: Four threshold levels (warning, critical, extreme, apocalyptic)
- **Exponential Growth Detection**: Identifies when growth rate exceeds 150%
- **Global Statistics**: Tracks total users and aggregate notification counts
- **Contract Pause Mechanism**: Owner-controlled emergency pause functionality

**Public Functions:**
- `track-notification-count`: Record new notification count with automatic growth analysis
- `reset-notification-count`: Reset user's current count to zero
- `pause-contract` / `resume-contract`: Emergency controls (owner only)

**Read-Only Functions:**
- `get-user-notifications`: Retrieve user's notification data
- `get-notification-history`: Access historical records by timestamp
- `get-user-growth-stats`: View growth metrics and statistics
- `get-user-alerts`: Check alert counter history
- `get-current-alert-level`: Get real-time alert status
- `get-total-tracked-users` / `get-global-notification-count`: Global metrics

#### 2. mark-all-as-read-shame-detector.clar (393 lines)

A behavioral analysis system that detects and scores mass notification clearing events.

**Features:**
- **Clearing Event Tracking**: Records every "mark all as read" action with timestamps
- **Shame Score Calculation**: Algorithmic scoring based on amount and frequency
- **Shame Level Classification**: Four levels (low, medium, high, extreme)
- **Mass Clear Detection**: Identifies when 20+ notifications are cleared at once
- **Panic Clear Detection**: Flags rapid successive clearing (within 10 blocks)
- **Behavioral Pattern Analysis**: Tracks intervals, avoidance scores, and panic behaviors
- **Leaderboard System**: Ranks users by total shame score
- **Historical Records**: Complete audit trail of all clearing events

**Public Functions:**
- `record-clear-event`: Log a notification clearing event with shame scoring
- `acknowledge-shame`: Retrieve your total shame score
- `deactivate-contract` / `activate-contract`: Owner controls

**Read-Only Functions:**
- `get-user-clearing-record`: View clearing history and statistics
- `get-clearing-event`: Access specific event details
- `get-user-shame-stats`: Retrieve shame metrics and levels
- `get-user-behavior-patterns`: Analyze behavioral patterns
- `get-shame-leaderboard-entry`: Check leaderboard ranking
- `get-total-shame-events` / `get-global-cleared-count`: Global statistics
- `calculate-user-shame-rank`: Calculate relative ranking

## Technical Details

**Language:** Clarity (Stacks blockchain)  
**Total Lines of Code:** 705 lines across both contracts  
**Testing:** All contracts pass `clarinet check` validation  
**No External Dependencies:** Pure Clarity implementation with no cross-contract calls or traits

### Data Structures

Both contracts utilize efficient map-based storage for:
- Per-user tracking and statistics
- Historical event records
- Behavioral analytics
- Global aggregates

### Error Handling

Comprehensive error codes for:
- Unauthorized access attempts
- Invalid input validation
- Missing data scenarios
- Owner-only operation enforcement

## Validation

```bash
✔ 2 contracts checked
```

Both contracts have been validated using `clarinet check` and contain no syntax errors or type issues.

## Design Decisions

1. **No Cross-Contract Calls**: Keeps contracts independent and reduces complexity
2. **Immutable History**: All events are permanently recorded for transparency
3. **Algorithmic Scoring**: Shame and growth scores are calculated deterministically
4. **Owner Controls**: Emergency pause/deactivate mechanisms for safety
5. **Comprehensive Read-Only Functions**: Enables rich data analysis and UI integration

## Future Enhancements

Potential improvements for future iterations:
- NFT badges for shame level achievements
- Time-weighted analysis for trend detection
- Social comparison features
- Integration with notification providers

## Testing

Run tests with:
```bash
npm install
npm test
```

Validate syntax:
```bash
clarinet check
```

## Deployment

These contracts are ready for deployment to Stacks Testnet or Mainnet:
```bash
clarinet deploy --testnet
```

---

**Note:** While presented with humor, this project addresses genuine digital wellbeing concerns around notification overload and attention management.
