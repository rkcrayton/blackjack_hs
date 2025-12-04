#!/bin/bash

# Test script for Blackjack game
# This script compiles the game and runs several test sessions

echo "=========================================="
echo "Blackjack Test Script"
echo "=========================================="
echo ""

# Compile the game
echo "Compiling BlackJack.hs..."
ghc -o blackjack BlackJack.hs 2>&1

if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed!"
    exit 1
fi

echo "Compilation successful!"
echo ""

# Test 1: Basic game - stand immediately
echo "=========================================="
echo "Test 1: Stand on initial hand"
echo "=========================================="
printf "42\ns\nn\n" | ./blackjack > ./test_results/test1_output.txt
echo ""

# Test 2: Hit once then stand
echo "=========================================="
echo "Test 2: Hit once then stand"
echo "=========================================="
printf "123\nh\ns\nn\n" | ./blackjack > ./test_results/test2_output.txt
echo ""

# Test 3: Multiple rounds
echo "=========================================="
echo "Test 3: Play multiple rounds"
echo "=========================================="
printf "999\ns\ny\nh\ns\ny\ns\nn\n" | ./blackjack > ./test_results/test3_output.txt
echo ""

# Test 4: Invalid input handling
echo "=========================================="
echo "Test 4: Invalid input handling"
echo "=========================================="
printf "55\nx\nh\ns\nz\nn\n" | ./blackjack > ./test_results/test4_output.txt
echo ""

# Test 5: Bust scenario (keep hitting)
echo "=========================================="
echo "Test 5: Keep hitting until bust"
echo "=========================================="
printf "777\nh\nh\nh\nh\nh\nn\n" | ./blackjack  > ./test_results/test5_output.txt
echo ""

# Test 6: Test ace handling with specific seed
echo "=========================================="
echo "Test 6: Testing with seed 13 (dealer gets ace)"
echo "=========================================="
printf "13\ns\nn\n" | ./blackjack > ./test_results/test6_output.txt
echo ""

# Test 7: Longer session
echo "=========================================="
echo "Test 7: Extended play session (5 rounds)"
echo "=========================================="
printf "2024\ns\ny\nh\ns\ny\ns\ny\nh\nh\ns\ny\ns\nn\n" | ./blackjack > ./test_results/test7_output.txt
echo ""

# Test 8: 200 rounds
echo "=========================================="
echo "Test 8: Extended stress test (200 rounds)"
echo "=========================================="
printf "12345\n$(for i in $(seq 1 200); do echo -n "s\ny\n"; done)n\nn\n" | ./blackjack > ./test_results/test8_output.txt | tail -5
echo ""

echo "=========================================="
echo "All tests completed!"
echo "=========================================="