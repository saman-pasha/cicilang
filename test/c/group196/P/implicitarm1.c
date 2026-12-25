/* an arm that calls what nothing declares keeps the type that it has: a comma's right operand is no int */
int printf(const char *, ...);
int main(int argc, char **argv) {
    char *p = argc > 9 ? 0 : (nowhere(3), "x");
    (void) argv; printf("%s\n", p);
    return 0;
}

