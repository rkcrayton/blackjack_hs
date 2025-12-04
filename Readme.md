# Blackjack in Haskell

This is a simple command-line blackjack game I wrote in Haskell for my programming assignment. The game lets you play blackjack against a dealer with the standard rules.

## Files

- `BlackJack.hs` - The main source file containing all the game code
- `test_blackjack.sh` - Automated test script
- `test_results` - Results from testing script
    - [test1_output](./test_results/test1_output.txt)
    - [test2_output](./test_results/test2_output.txt)
    - [test3_output](./test_results/test3_output.txt)
    - [test4_output](./test_results/test4_output.txt)
    - [test5_output](./test_results/test5_output.txt)
    - [test6_output](./test_results/test6_output.txt)
    - [test7_output](./test_results/test7_output.txt)
    - [test8_output](./test_results/test8_output.txt)

## Building

You need GHC installed to build this project.

To compile the game, run:

```
ghc -o blackjack BlackJack.hs
```

This will create an executable called `blackjack` (or `blackjack.exe` on Windows).

## Running

After building, run the game with:

```
./blackjack
```

The game will ask you to enter a seed number. This is used for the random number generator since we weren't allowed to use any external random libraries. Just enter any integer you want - different seeds will give you different cards.

Then you can play by entering `h` to hit or `s` to stand. After each round it asks if you want to play again. The game keeps track of your wins, losses, and ties throughout the session.

## Testing

I wrote a test script that automatically runs several game scenarios. To run it:

```
chmod +x test_blackjack.sh
./test_blackjack.sh
```

The script compiles the game and then runs these tests:

| Test | Description |
|------|-------------|
| 1 | Stand on initial hand |
| 2 | Hit once then stand |
| 3 | Play multiple rounds |
| 4 | Invalid input handling |
| 5 | Keep hitting until bust |
| 6 | Ace handling (dealer gets ace) |
| 7 | Extended 5-round session |
| 8 | Extended 200-round session|

### What the tests verify

- **Card dealing**: Cards are dealt and displayed correctly
- **Hand value calculation**: Values add up correctly for all card types
- **Ace flexibility**: Aces switch from 11 to 1 when needed to avoid busting
- **Dealer**: Dealer hits until 17 or higher
- **Bust detection**: Player busts are caught immediately
- **Win/Loss/Tie logic**: All three outcomes work correctly
- **Score tracking**: Score persists across rounds
- **Invalid input handling**: Wrong characters prompt for correct input


## How it Works

I implemented my own pseudo-random number generator using a Linear Congruential Generator (LCG). The formula is:

```
nextSeed = (a * seed + c) mod m
```

The seed gets passed through all the functions that need randomness, and each function returns the updated seed along with its result.

Cards are represented as a simple enum type with 13 values (Ace through King). I decided not to include suits since they don't actually matter for blackjack scoring.

The hand value calculation handles aces properly - it counts them as 11 unless that would bust the hand, then it counts them as 1.

## Limitations

- Since I wrote my own RNG, duplicates are possible
- No splitting or doubling down, just basic hit/stand
- Text only
