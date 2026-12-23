/* C23's constexpr objects among the file's others (1.6.196): the word before the object's type, back to the last `;' or brace */
int p0 = 1; static const int p1 = 3; constexpr int c4 = 4; int p2 = 8; constexpr int c3 = 3;
static constexpr long c16 = 16, c5 = 5;
struct s { int constexpr_like; } v = { 1 }; int after = 8;
alignas(after) int x4; alignas(p1) int x5;
alignas(c4) int x1; alignas(c16) char x3;
alignas(c3) int x2;
constexpr unsigned long c6 = c3 * 2; alignas(c6) int x6;
int main(void) { return 0; }
