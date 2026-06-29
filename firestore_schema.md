# Firestore Schema — Office Cricket League

Designed so Modules 2–6 (Team Generator, Live Scoring, Stats, Leaderboards) slot
in without restructuring Module 1's data. Collections marked **[Module N]** don't
exist yet in the code — they're specified now so the schema never has to change later.

## `users/{uid}`  *(Module 1 — built)*
```
email: string
displayName: string
role: "admin" | "player"
linkedPlayerId: string | null   // optional link to a players/{id} doc
createdAt: timestamp
```

## `players/{playerId}`  *(Module 1 — built)*
```
name: string
nameLower: string        // lowercase mirror of `name`, enables prefix search
nickname: string
jerseyNumber: number
role: "Batter" | "Bowler" | "All Rounder" | "Wicket Keeper"
battingStyle: string
bowlingStyle: string
photoUrl: string | null
isActive: boolean
birthday: timestamp | null
mobileNumber: string | null
notes: string | null
matchesPlayed: number      // denormalized counter, incremented when a match ends
createdAt: timestamp
```
**Why `matchesPlayed` lives here instead of being computed live:** with up to 20
players and potentially hundreds of matches over a season, counting on every
read is wasteful. It's incremented once, server-side, when a match is finalized
(Module 4's `finalizeMatch` Cloud Function or client-side batch write).

## `matches/{matchId}`  *(Module 2/3 — schema reserved now)*
```
matchNumber: number
venue: string
matchDate: timestamp
overs: number
playersPerTeam: number
teamAName: string
teamBName: string
teamAPlayerIds: array<string>
teamBPlayerIds: array<string>
captainA: string (playerId)
viceCaptainA: string (playerId)
captainB: string (playerId)
viceCaptainB: string (playerId)
tossWinnerTeam: "A" | "B"
tossDecision: "bat" | "bowl"
status: "upcoming" | "live" | "completed"
weather: string | null
result: {                     // populated when status = "completed"
  winningTeam: "A" | "B" | "tie"
  winningMargin: string        // e.g. "32 runs" or "4 wickets"
  playerOfMatchId: string
  bestBatterId: string
  bestBowlerId: string
  bestFielderId: string
} | null
createdAt: timestamp
```

### `matches/{matchId}/innings/{inningsId}`  *(Module 3)*
```
battingTeam: "A" | "B"
totalRuns: number
totalWickets: number
totalOvers: number          // e.g. 14.3
extras: { wides, noBalls, byes, legByes: number }
currentRunRate: number
requiredRunRate: number | null
projectedScore: number | null
```

### `matches/{matchId}/innings/{inningsId}/balls/{ballId}`  *(Module 3)*
Every single ball, in order — this is the ledger everything else (stats,
commentary, undo) is derived from.
```
overNumber: number
ballNumberInOver: number
strikerId: string
nonStrikerId: string
bowlerId: string
runs: number                // runs off the bat
extraType: "wide" | "noBall" | "bye" | "legBye" | null
isWicket: boolean
wicketType: "caught" | "bowled" | "runOut" | "stumped" | "lbw" |
            "hitWicket" | "retiredHurt" | null
dismissedPlayerId: string | null
fielderIds: array<string>   // catcher / run-out fielder / direct hit
commentary: string | null
isOverthrow: boolean
timestamp: timestamp
```
**Undo/Edit support:** "Undo Last Ball" deletes the most recent doc in this
subcollection (ordered by `timestamp`) and decrements the innings totals.
"Edit Previous Ball" updates the doc in place and replays totals — both
operations should run inside a Firestore transaction to avoid race conditions
if two admins are scoring simultaneously.

## `career_stats/{playerId}`  *(Module 4/5)*
One doc per player, updated transactionally at the end of every match —
this is what Leaderboards and Player Profile read from, so they never need
to scan every match/ball doc live.
```
careerRuns, careerBalls, careerWickets, careerOvers: number
careerFours, careerSixes: number
careerFifties, careerHundreds, careerDucks: number
highestScore: number
bestBowlingFigures: string        // e.g. "5/23"
fiveWicketHauls: number
catches, runOuts, stumpings, directHits, missedChances: number
matchesWon, matchesLost: number
mvpAwards: number
lastUpdated: timestamp
```

## `seasons/{seasonId}`  *(Module 5)*
Supports Monthly/Yearly leaderboard filters without re-aggregating from scratch.
```
label: string              // "June 2026" or "2026"
startDate, endDate: timestamp
topRunsPlayerId, topWicketsPlayerId: string  // cached "Orange/Purple Cap"
```

## `notifications/{notificationId}`  *(Module 6)*
```
type: "matchStarted" | "matchFinished" | "playerOfMatch" | "birthday"
title: string
body: string
relatedMatchId: string | null
relatedPlayerId: string | null
createdAt: timestamp
```

---

## Indexes you'll need to add (Firestore will prompt you with a direct link
the first time a query needs one — just click it):
- `players`: composite index on `isActive` + `jerseyNumber` (for the active-only sorted list)
- `matches`: composite index on `status` + `matchDate` (for Dashboard's "Upcoming/Recent")
- `balls` subcollection: index on `timestamp` (for ordered ball-by-ball + undo)

## Security model (high level — full rules file comes with Module 3 once
writes get more complex):
- Anyone authenticated can **read** `players`, `matches`, `career_stats`.
- Only docs in `users/{uid}` with `role == "admin"` can **write** to `players`,
  `matches`, and anything under it.
- Regular players can never write match/score data directly — this matches
  your spec ("Only Admin can start/end match, add/edit/delete players").
