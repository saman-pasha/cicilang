/* <span.pl>: a span's element holds no pointer or owns what it points to, as a vector's (0.295, 1.6.143) */
#include <span.pl>
int main(int argc, char **argv) {
    span<char *> s = {argv, (size_t)argc};
    return (int)len(s);
}
