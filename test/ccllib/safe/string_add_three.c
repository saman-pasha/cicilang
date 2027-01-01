/* <string.pl>: `a + b + c' is C++'s since 1.6.214, its strings with no name dropped at the end of the full expression, so a view
   and a pointer of its characters end there, where std:: leaves them dangling (0.291 refused the sum) */
#include <string.pl>
int main(void) {
    string a = "a", b = "b", c = "c";
    const char *p = c_str(a + b + c);
    return *p;
}
