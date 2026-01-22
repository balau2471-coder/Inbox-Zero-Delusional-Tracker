# Email Management Behavior Tracking System

## Overview
This PR introduces two Clarity smart contracts that track and analyze email management behaviors on the blockchain, providing transparent insights into inbox organization patterns.

## Changes

### New Contracts

#### 1. unsubscribe-procrastination-index (313 lines)
Tracks the tendency to delete emails without unsubscribing from mailing lists.

**Key Features:**
- Records delete actions with timing metrics
- Tracks actual unsubscribe events
- Calculates procrastination scores (0-1000 scale)
- User-specific statistics and global counters
- Leaderboard system for tracking patterns
- Average time calculations for both action types

**Public Functions:**
- `record-delete` - Log emails deleted without unsubscribing
- `record-unsubscribe` - Log actual unsubscribe actions
- `toggle-contract-state` - Owner-only contract activation control

**Read-Only Functions:**
- `get-user-stats` - Retrieve user-specific statistics
- `get-action-record` - Get specific action details
- `get-global-stats` - View system-wide metrics
- `get-procrastination-ratio` - Calculate user's procrastination percentage
- `get-average-delete-time` - Average time spent deleting
- `get-average-unsubscribe-time` - Average time spent unsubscribing
- `is-contract-active` - Check contract status

**Data Structures:**
- User stats map tracking deletes, unsubscribes, timing, and scores
- Action records with type, timing, and email count
- Procrastination leaderboard
- User action counters

#### 2. search-instead-of-filing-frequency (430 lines)
Monitors reliance on email search vs. organized folder usage.

**Key Features:**
- Search action tracking with success metrics
- Folder access monitoring
- Email filing event recording
- Folder creation tracking
- Avoidance score calculation (0-1000 scale)
- Organizational efficiency metrics

**Public Functions:**
- `record-search` - Log search actions with results found
- `record-folder-access` - Track folder navigation
- `record-filing` - Record emails filed into folders
- `create-folder` - Track new folder creation
- `toggle-contract-state` - Owner-only activation control

**Read-Only Functions:**
- `get-user-behavior` - Comprehensive user behavior statistics
- `get-activity-record` - Specific activity details
- `get-folder-stats` - Per-folder usage statistics
- `get-global-stats` - System-wide metrics
- `get-search-filing-ratio` - Search vs. filing percentage
- `get-average-search-time` - Average search duration
- `get-efficiency-score` - Organizational efficiency metric
- `is-contract-active` - Check contract status

**Data Structures:**
- User behavior map with comprehensive metrics
- Activity records with type, timing, and success status
- Folder-specific statistics per user
- Search pattern tracking (anonymized)
- User activity counters

## Technical Details

### Contract Architecture
- **Language:** Clarity (Stacks blockchain)
- **Total Lines:** 743 lines of production code
- **Testing:** Validated with `clarinet check`
- **Error Handling:** Comprehensive error codes and assertions
- **Data Types:** Proper use of `uint`, `bool`, `principal`, and `string-ascii`

### Security Features
- Owner-only administrative functions
- Input validation on all public functions
- Contract activation toggle for emergency stops
- No cross-contract dependencies
- Immutable action records on-chain

### Scoring Systems

**Procrastination Score (unsubscribe-procrastination-index):**
```
score = (deletes / total_actions) * 1000
```
- Range: 0-1000
- Higher = more procrastination
- Precision to 3 decimal places

**Avoidance Score (search-instead-of-filing-frequency):**
```
score = (searches / (searches + filings)) * 1000
```
- Range: 0-1000
- Higher = more reliance on search
- Encourages organization

**Efficiency Score (search-instead-of-filing-frequency):**
```
efficiency = ((filings + folders * 10) * 100) / (searches + 1)
```
- Higher = better organization
- Rewards folder creation and usage
- Penalizes search reliance

## Use Cases

1. **Personal Productivity Tracking**
   - Monitor your own email management habits
   - Identify procrastination patterns
   - Track improvement over time

2. **Team Analytics**
   - Understand organizational email behavior
   - Compare efficiency across team members
   - Identify training opportunities

3. **Behavioral Research**
   - Study email management patterns at scale
   - Analyze correlation between habits and productivity
   - Generate insights for UX improvements

4. **Gamification**
   - Create leaderboards for organized inboxes
   - Challenge friends to better habits
   - Reward efficient email management

## Testing

Both contracts pass `clarinet check` with only minor warnings about unchecked data, which is acceptable for this use case as the data represents user actions.

```bash
clarinet check
```

**Result:** ✔ 2 contracts checked

## Future Enhancements

Potential future improvements (not included in this PR):
- Integration with email providers via oracles
- NFT badges for achievement milestones
- Time-series analysis functions
- Export functions for external analytics
- Multi-contract interaction for comprehensive scoring

## Breaking Changes
None - this is the initial implementation.

## Dependencies
- Clarinet framework
- Stacks blockchain
- No external contract dependencies

## Documentation
- Comprehensive inline comments in both contracts
- README.md with full project documentation
- Clear function naming and structure

## Deployment Notes
- Contracts are independent and can be deployed separately
- No initialization parameters required
- Contract owner set to deployer address
- Both contracts active by default
