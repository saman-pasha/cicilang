/* <string.pl>: a text is made the value of a string parameter since 1.6.214, as C++ makes one; a number is not, as
   std::string has no constructor of one (0.291) */
#include <string.pl>
static size_t count(string who) { return len(who); }
int main(void) { return (int)count(5); }
