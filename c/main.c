#include <stdlib.h>
#include <stdbool.h>
#include <stdio.h>
#include "time.h"

#define BOARD_SIZE 10
#define MINE_AMOUNT 8

char CHAR_MINE = '*';
char CHAR_EMPTY = '_';
char CHAR_HIDDEN = '#';

int randomIntInRange(int min, int max)
{
    return rand() % (max - min + 1) + min;
}

int randomIntMax(int max)
{
    return rand() % max;
}

void fillMatrix(char board[][BOARD_SIZE], char charToFill)
{
    for (int y = 0; y < BOARD_SIZE; y++)
    {
        for (int x = 0; x < BOARD_SIZE; x++)
        {
            board[y][x] = charToFill;
        }
    }
}

bool isInBounds(int x, int y)
{
    return x >= 0 && x < BOARD_SIZE && y >= 0 && y < BOARD_SIZE;
}

char intToChar(int number)
{
    return (char)(number + '0');
}

int countAdjacentMines(char board[][BOARD_SIZE], int x, int y)
{
    int count = 0;

    for (int dy = -1; dy <= 1; dy++)
    {
        for (int dx = -1; dx <= 1; dx++)
        {
            if (dx == 0 && dy == 0)
            {
                continue; // Skip the current cell
            }

            int newX = x + dx;
            int newY = y + dy;

            if (isInBounds(newX, newY) && board[newY][newX] == CHAR_MINE)
            {
                count++;
            }
        }
    }

    return count;
}

void placeNumbers(char board[][BOARD_SIZE])
{
    for (int y = 0; y < BOARD_SIZE; y++)
    {
        for (int x = 0; x < BOARD_SIZE; x++)
        {
            if (board[y][x] == CHAR_MINE)
            {
                continue;
            }

            int count = countAdjacentMines(board, x, y);

            if (count > 0)
            {
                board[y][x] = intToChar(count);
            }
        }
    }
}

void newGameMatrix(char board[][BOARD_SIZE])
{
    fillMatrix(board, CHAR_EMPTY);

    for (int i = 0; i < MINE_AMOUNT; i++)
    {
        int randomX = randomIntMax(BOARD_SIZE);
        int randomY = randomIntMax(BOARD_SIZE);

        if (board[randomY][randomX] == CHAR_MINE)
        {
            i--;
        }
        else
        {
            board[randomY][randomX] = CHAR_MINE;
        }
    }

    placeNumbers(board);
}

void floodUncover(char board[][BOARD_SIZE], char playerBoard[][BOARD_SIZE], int x, int y)
{
    if (!isInBounds(x, y) || playerBoard[y][x] != CHAR_HIDDEN)
    {
        return;
    }

    // If it's a number or a mine, just uncover and stop
    if (board[y][x] == CHAR_MINE || (board[y][x] >= '1' && board[y][x] <= '8'))
    {
        playerBoard[y][x] = board[y][x];
        return;
    }

    playerBoard[y][x] = board[y][x];

    // Expand up
    floodUncover(board, playerBoard, x, y - 1);
    // Expand down
    floodUncover(board, playerBoard, x, y + 1);
    // Expand left
    floodUncover(board, playerBoard, x - 1, y);
    // Expand right
    floodUncover(board, playerBoard, x + 1, y);
}

bool checkWin(char board[][BOARD_SIZE], char playerBoard[][BOARD_SIZE])
{
    for (int y = 0; y < BOARD_SIZE; y++)
    {
        for (int x = 0; x < BOARD_SIZE; x++)
        {
            if (board[y][x] != CHAR_MINE && playerBoard[y][x] == CHAR_HIDDEN)
            {
                return false;
            }
        }
    }

    printf("Congratulations! You've cleared the board!\n");
    return true;
}

void printMatrix(char board[][BOARD_SIZE])
{
    printf("  "); // Initial spacing for row numbers
    for (int i = 0; i < BOARD_SIZE; i++)
    {
        printf("%d ", i); // Print column numbers
    }
    printf("\n");

    for (int y = 0; y < BOARD_SIZE; y++)
    {
        printf("%d ", y); // Print row numbers

        for (int x = 0; x < BOARD_SIZE; x++)
        {
            printf("%c ", board[y][x]);
        }
        printf("\n");
    }
}

int main()
{
    srand(time(NULL));

    // board is a square 2‑D array
    char gameMatrix[BOARD_SIZE][BOARD_SIZE];
    char playerBoard[BOARD_SIZE][BOARD_SIZE];

    newGameMatrix(gameMatrix);
    fillMatrix(playerBoard, CHAR_HIDDEN);

    printf("✝ Welcome to HolySweeper!\n");
    printf("The board is %d by %d and has %d mines.\n", BOARD_SIZE, BOARD_SIZE, MINE_AMOUNT);
    printf("You must reveal all non-mine cells to win.\n\n");

    bool gameLoop = true;

    printMatrix(playerBoard);

    while (gameLoop)
    {
        int x, y;
        printf("Enter coordinates to reveal (x,y): ");

        if (scanf("%d,%d", &x, &y) != 2)
        {
            printf("Invalid input. Please enter two numbers.\n");

            // clear invalid scanf input
            int c;
            while ((c = getchar()) != '\n' && c != EOF)
                ;

            continue;
        }

        if (!isInBounds(x, y))
        {
            printf("Coordinates out of bounds. Please try again.\n");
            continue;
        }

        if (gameMatrix[y][x] == CHAR_MINE)
        {
            printf("Game Over! You hit a mine at (%d, %d).\n", x, y);
            gameLoop = false;
            printf("The board was:\n");
            printMatrix(gameMatrix);
        }
        else
        {
            floodUncover(gameMatrix, playerBoard, x, y);

            // Check for win condition
            bool won = checkWin(gameMatrix, playerBoard);

            gameLoop = !won;

            printMatrix(playerBoard);
        }
    }

    return 0;
}