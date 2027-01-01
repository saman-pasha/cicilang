// FLAGS: -std=c17
#include <stdio.h>
#define S(x) #x
#define F(x, ...) #x
int main(void) { printf("%s\n", F(1'000, 2'0)); return 0; }
