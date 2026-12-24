/* cicilang 1.6.214: excess items after a string literal in braces */
char a[] = {"a", "b"};
char b[4] = {"abc", 1};
char c[2] = {"abc"};
char *d[] = {"a", "b"};
char e[2][4] = {{"abc", 1}, {"d"}};
char g[] = {"a" "b", 2, 3};
struct S { char s[4]; int n; } h = {{"abc", 1}, 2};
void f(void) { char a1[] = {"a", "b"}; char b1[4] = {"abc", 1}; struct S h1 = {{"abc", 1}, 2}; (void)a1; (void)b1; (void)h1; }
int main(void) { return sizeof a + sizeof g + b[1] + h.n; }
