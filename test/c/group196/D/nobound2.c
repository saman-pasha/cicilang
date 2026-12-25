extern int a[];
_Static_assert(sizeof(int[]) == 4, "x");
int k = sizeof(a) + 1;
int main(void) { return 0; }
