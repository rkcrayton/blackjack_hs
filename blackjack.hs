module Main where

-- Card representation
data Card = Ace | Two | Three | Four | Five | Six | Seven
          | Eight | Nine | Ten | Jack | Queen | King
    deriving (Show, Eq, Enum)

-- Hand representation
type Hand = [Card]

-- Game outcome
data Result = PlayerWins | DealerWins | Tie
    deriving (Show, Eq)

-- Score tracking
data Score = Score { playerWins :: Int, dealerWins :: Int, ties :: Int }
    deriving (Eq)

-- Show instance for Score
instance Show Score where
    show (Score pw dw t) = "Player: " ++ show pw ++ " | Dealer: " ++ show dw ++ " | Ties: " ++ show t

-- Initial score
initialScore :: Score
initialScore = Score 0 0 0

-- Update score based on result
updateScore :: Result -> Score -> Score
updateScore PlayerWins (Score pw dw t) = Score (pw + 1) dw t
updateScore DealerWins (Score pw dw t) = Score pw (dw + 1) t
updateScore Tie        (Score pw dw t) = Score pw dw (t + 1)

-- Random number generation
type Seed = Int

lcgA :: Int
lcgA = 1664525

lcgC :: Int
lcgC = 1013904223

lcgM :: Int
lcgM = 2^32

nextSeed :: Seed -> Seed
nextSeed seed = (lcgA * seed + lcgC) `mod` lcgM

randomInt :: Int -> Seed -> (Int, Seed)
randomInt n seed = (newSeed `mod` n, newSeed)
    where newSeed = nextSeed seed

randomCard :: Seed -> (Card, Seed)
randomCard seed = (toEnum n, newSeed)
    where (n, newSeed) = randomInt 13 seed

-- Deal n cards
dealCards :: Int -> Seed -> ([Card], Seed)
dealCards 0 seed = ([], seed)
dealCards n seed = (card : restCards, finalSeed)
    where
        (card, seedAfterCard) = randomCard seed
        (restCards, finalSeed) = dealCards (n - 1) seedAfterCard

-- Card and hand values
cardValue :: Card -> Int
cardValue Ace = 11
cardValue Two = 2
cardValue Three = 3
cardValue Four = 4
cardValue Five = 5
cardValue Six = 6
cardValue Seven = 7
cardValue Eight = 8
cardValue Nine = 9
cardValue Ten = 10
cardValue Jack = 10
cardValue Queen = 10
cardValue King = 10

countAces :: Hand -> Int
countAces hand = length (filter (== Ace) hand)

handValue :: Hand -> Int
handValue hand = adjustForAces total (countAces hand)
    where
        total = sum (map cardValue hand)
        
        adjustForAces :: Int -> Int -> Int
        adjustForAces value 0 = value
        adjustForAces value aces
            | value > 21 = adjustForAces (value - 10) (aces - 1)
            | otherwise  = value

isBust :: Hand -> Bool
isBust hand = handValue hand > 21

-- Game logic
determineWinner :: Hand -> Hand -> Result
determineWinner playerHand dealerHand
    | isBust playerHand                     = DealerWins
    | isBust dealerHand                     = PlayerWins
    | playerValue > dealerValue             = PlayerWins
    | dealerValue > playerValue             = DealerWins
    | otherwise                             = Tie
    where
        playerValue = handValue playerHand
        dealerValue = handValue dealerHand

dealerPlay :: Hand -> Seed -> (Hand, Seed)
dealerPlay hand seed
    | handValue hand >= 17 = (hand, seed)
    | otherwise            = dealerPlay (card : hand) newSeed
    where
        (card, newSeed) = randomCard seed
        
showHand :: Hand -> String
showHand hand = joinWith ", " (map show hand)
    where
        joinWith :: String -> [String] -> String
        joinWith _ []     = ""
        joinWith _ [x]    = x
        joinWith sep (x:xs) = x ++ sep ++ joinWith sep xs

showHandWithValue :: Hand -> String
showHandWithValue hand = showHand hand ++ " (value: " ++ show (handValue hand) ++ ")"

-- Main entry point
main :: IO ()
main = do
    putStrLn "Welcome to Blackjack!"
    putStrLn "Enter a seed (any integer):"
    seedInput <- getLine
    let seed = read seedInput :: Int
    gameLoop seed initialScore

-- Main game loop 
gameLoop :: Seed -> Score -> IO ()
gameLoop seed score = do
    (finalSeed, result) <- playRound seed
    let newScore = updateScore result score
    putStrLn ""
    putStrLn ("Score - " ++ show newScore)
    putStrLn ""
    putStrLn "Play again? (y/n)"
    choice <- getLine
    case choice of
        "y" -> gameLoop finalSeed newScore
        "n" -> do
            putStrLn ""
            putStrLn ("Final Score - " ++ show newScore)
            putStrLn "Thanks for playing!"
        _   -> do
            putStrLn "Please enter 'y' or 'n'"
            putStrLn "Play again? (y/n)"
            retry finalSeed newScore
    where
        retry s sc = do
            c <- getLine
            case c of
                "y" -> gameLoop s sc
                "n" -> do
                    putStrLn ""
                    putStrLn ("Final Score - " ++ show sc)
                    putStrLn "Thanks for playing!"
                _   -> retry s sc

-- Play a single round
playRound :: Seed -> IO (Seed, Result)
playRound seed = do
    -- Deal initial hands
    let (playerInitial, seedAfterPlayer) = dealCards 2 seed
    let (dealerInitial, seedAfterDealer) = dealCards 2 seedAfterPlayer
    
    -- Player's turn
    putStrLn ""
    putStrLn ("Dealer shows: " ++ show (head dealerInitial))
    (playerFinal, seedAfterPlayerTurn) <- playerTurn playerInitial seedAfterDealer
    
    -- Check for player bust
    if isBust playerFinal
        then do
            putStrLn ("Your final hand: " ++ showHandWithValue playerFinal)
            putStrLn "Bust! Dealer wins."
            return (seedAfterPlayerTurn, DealerWins)
        else do
            -- Dealer's turn
            putStrLn ""
            putStrLn "Dealer's turn..."
            let (dealerFinal, finalSeed) = dealerPlay dealerInitial seedAfterPlayerTurn
            putStrLn ("Dealer's hand: " ++ showHandWithValue dealerFinal)
            putStrLn ("Your hand: " ++ showHandWithValue playerFinal)
            
            -- Determine winner
            let result = determineWinner playerFinal dealerFinal
            putStrLn ""
            case result of
                PlayerWins -> putStrLn "You win!"
                DealerWins -> putStrLn "Dealer wins."
                Tie        -> putStrLn "It's a tie!"
            return (finalSeed, result)

playerTurn :: Hand -> Seed -> IO (Hand, Seed)
playerTurn hand seed = do
    putStrLn ("Your hand: " ++ showHandWithValue hand)
    putStrLn "Hit or Stand? (h/s)"
    choice <- getLine
    case choice of
        "h" -> do
            let (card, newSeed) = randomCard seed
            let newHand = card : hand
            putStrLn ("You drew: " ++ show card)
            if isBust newHand
                then return (newHand, newSeed)
                else playerTurn newHand newSeed
        "s" -> return (hand, seed)
        _   -> do
            putStrLn "Please enter 'h' or 's'"
            playerTurn hand seed