#define BOARD_SIZE 10
#define MINE_AMOUNT 8
#define NULL 0
#define EOF -1

extern "c" I64 scanf(U8 *fmt, ...);
extern "c" I64 getchar();
extern "c" I64 rand();
extern "c" U0  srand(I64 seed);
extern "c" I64 time(I64 *t);

I64 CHAR_MINE = '*';
I64 CHAR_EMPTY = '_';
I64 CHAR_HIDDEN = '#';

I64 randomIntInRange(I64 min, I64 max)
{
    return rand() % (max - min + 1) + min;
}

I64 randomIntMax(I64 max)
{
    return rand() % max;
}

U0 fillMatrix(I64 board[][BOARD_SIZE], I64 charToFill)
{
    for (I64 y = 0; y < BOARD_SIZE; y++) {
        for (I64 x = 0; x < BOARD_SIZE; x++) {
            board[y][x] = charToFill;
        }
    }
}

Bool isInBounds(I64 x, I64 y)
{
    return x >= 0 && x < BOARD_SIZE && y >= 0 && y < BOARD_SIZE;
}

I64 intToChar(I64 number)
{
    return (number + '0');
}

I64 countAdjacentMines(I64 board[][BOARD_SIZE], I64 x, I64 y)
{
    I64 count = 0;

    for (I64 dy = -1; dy <= 1; dy++) {
        for (I64 dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) {
                continue; // Skip the current cell
            }

            I64 newX = x + dx;
            I64 newY = y + dy;

            if (isInBounds(newX, newY) && board[newY][newX] == CHAR_MINE) {
                count++;
            }
        }
    }

    return count;
}

U0 placeNumbers(I64 board[][BOARD_SIZE])
{
    for (I64 y = 0; y < BOARD_SIZE; y++) {
        for (I64 x = 0; x < BOARD_SIZE; x++) {
            if (board[y][x] == CHAR_MINE) {
                continue;
            }

            I64 count = countAdjacentMines(board, x, y);

            if (count > 0) {
                board[y][x] = intToChar(count);
            }
        }
    }
}

U0 newGameMatrix(I64 board[][BOARD_SIZE])
{
    fillMatrix(board, CHAR_EMPTY);

    for (I64 i = 0; i < MINE_AMOUNT; i++) {
        I64 randomX = randomIntMax(BOARD_SIZE);
        I64 randomY = randomIntMax(BOARD_SIZE);

        if (board[randomY][randomX] == CHAR_MINE) {
            i--;
        }
        else {
            board[randomY][randomX] = CHAR_MINE;
        }
    }

    placeNumbers(board);
}

U0 floodUncover(I64 board[][BOARD_SIZE], I64 playerBoard[][BOARD_SIZE], I64 x, I64 y)
{
    if (!isInBounds(x, y) || playerBoard[y][x] != CHAR_HIDDEN || board[y][x] == CHAR_MINE) {
        return;
    }

    if ((board[y][x] >= '1' && board[y][x] <= '8')) {
        playerBoard[y][x] = board[y][x];
        return;
    }

    playerBoard[y][x] = board[y][x];

    if (board[y][x] == CHAR_EMPTY) {
        floodUncover(board, playerBoard, x, y - 1);
        floodUncover(board, playerBoard, x, y + 1);
        floodUncover(board, playerBoard, x - 1, y);
        floodUncover(board, playerBoard, x + 1, y);
    }
}

Bool checkWin(I64 board[][BOARD_SIZE], I64 playerBoard[][BOARD_SIZE])
{
    for (I64 y = 0; y < BOARD_SIZE; y++) {
        for (I64 x = 0; x < BOARD_SIZE; x++) {
            if (board[y][x] != CHAR_MINE && playerBoard[y][x] == CHAR_HIDDEN) {
                return FALSE;
            }
        }
    }

    "Congratulations! You've cleared the board!\n";
    return TRUE;
}

U0 printMatrix(I64 board[][BOARD_SIZE])
{
    "  "; // Initial spacing for row numbers
    for (I64 i = 0; i < BOARD_SIZE; i++) {
        "%d ", i; // Print column numbers
    }
    "\n";

    for (I64 y = 0; y < BOARD_SIZE; y++) {
        "%d ", y; // Print row numbers

        for (I64 x = 0; x < BOARD_SIZE; x++) {
            "%c ", board[y][x];
        }
        "\n";
    }
}

I64 Main()
{
    srand(time(NULL));

    // board is a square 2‑D array
    I64 gameMatrix[BOARD_SIZE][BOARD_SIZE];
    I64 playerBoard[BOARD_SIZE][BOARD_SIZE];

    newGameMatrix(gameMatrix);
    fillMatrix(playerBoard, CHAR_HIDDEN);

    "✝ Welcome to HolySweeper!\n";
    "The board is %d by %d and has %d mines.\n", BOARD_SIZE, BOARD_SIZE, MINE_AMOUNT;
    "You must reveal all non-mine cells to win.\n\n";

    Bool gameLoop = TRUE;

    printMatrix(playerBoard);

    while (gameLoop)
    {
        I64 x, y;
        "Enter coordinates to reveal (x,y): ";

        if (scanf("%ld,%ld", &x, &y) != 2)
        {
            "Invalid input. Please enter two numbers.\n";

            // clear invalid scanf input
            I64 c;
            while ((c = getchar()) != '\n' && c != EOF)
                ;

            continue;
        }

        if (!isInBounds(x, y))
        {
            "Coordinates out of bounds. Please try again.\n";
            continue;
        }

        if (gameMatrix[y][x] == CHAR_MINE)
        {
            "Game Over! You hit a mine at (%d, %d).\n", x, y;
            gameLoop = FALSE;
            "The board was:\n";
            printMatrix(gameMatrix);
        }
        else
        {
            floodUncover(gameMatrix, playerBoard, x, y);

            // Check for win condition
            Bool won = checkWin(gameMatrix, playerBoard);

            gameLoop = !won;

            printMatrix(playerBoard);
        }
    }

    return 0;
}

Main;