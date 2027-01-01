/* refused: a number that two words of the type macro hold, and a list that no function makes (1.6.214) */
#include <variant.pl>
int main(void) { long l = 3; variant<int, double> v = l; return (int)index(v); }
