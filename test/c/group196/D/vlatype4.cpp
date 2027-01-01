#include <cstdio>
int main(int c, char **) { int n = c + 2; int a[n]; std::printf("%d %d\n", (int)sizeof(int[n]), (int)sizeof a); typedef int T[n]; std::printf("%d\n", (int)sizeof(T)); return 0; }
