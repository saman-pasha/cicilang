/* refused by name: an unordered container has no equal_range (1.6.214) */
#include <unordered_map.pl>
int main(void) { unordered_multimap<int, int> m; insert(m, 1, 2); r := equal_range(m, 1); return 0; }
