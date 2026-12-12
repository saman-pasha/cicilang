/* A LOCAL REFERENCE'S INITIALIZER (1.6.132): decltype of a parenthesized name is a reference, and a literal is a
   temporary, refused in clang++'s words */
int main() {
    int x = 1;
    decltype((x)) y = x + 1;
    return y;
}
