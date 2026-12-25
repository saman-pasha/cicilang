/* a file's later objects keep their words after one that is no constant */
int g(void);
int *h = (int[]){g()};
int a = 1.5;
int k = g();
char b = 300;
unsigned char c[2] = {1, 2.5};
