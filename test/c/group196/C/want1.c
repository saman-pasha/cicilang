#include <lk_w2.h>
#include <lk_w1.h>
#include <lk_w3.h>
#include <stdio.h>
#include <string.h>
int main(void) { printf("%zu %zu %zu\n", sizeof(lk_w_t), sizeof(lk_w3_t), strlen("abc")); return 0; }
