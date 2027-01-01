/* A BORROW OF AN OUTER OWN ARRAY STORED IN A BLOCK'S STATIC ARRAY OF ITS NAME (1.6.33; 1.6.127, whose rule lets a block's
   plain array hold the borrow): a static local outlives the function and holds no borrow that the check follows, and
   the words name the outer array by its own name */
#include <stdio.h>
#include <stdlib.h>
int main(void) {
    own int *arr[2] = { NULL, NULL };
    arr[0] = malloc(sizeof(int)); if (!arr[0]) return 1; *arr[0] = 5;
    int *e = arr[0];
    { static int *arr[2]; arr[0] = e; printf("%d\n", *arr[0]); }
    return 0;
}
