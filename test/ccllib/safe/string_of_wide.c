/* <basic_string.pl>: a basic_string's element is a character type (0.291; the five since 1.6.214): an int is none, as
   std::char_traits<int> is not there */
#include <basic_string.pl>
int main(void) {
    basic_string<int> w;
    return (int)len(w);
}
