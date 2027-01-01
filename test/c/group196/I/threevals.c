/* refused: a list of two values for an optional (1.6.214) */
#include <optional.pl>
int main(void) { optional<int> o = {1, 2}; return has_value(o); }
