/* <string_view.pl>: a basic_string_view's element is a character type (0.295; the five since 1.6.214): an int is none */
#include <string_view.pl>
int main(void) {
    basic_string_view<int> w;
    return (int)len(w);
}
