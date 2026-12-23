/* an arm that calls what nothing declares keeps the type that it has: a comma's right operand is no int */
int printf(const char *, ...);
int main(int argc, char **argv) {
    double d = argc > 9 ? 0 : (nowhere(1), 1.75), e = argc > 9 ? nowhere(2) : 2.5;
    char *p = argc > 9 ? 0 : (nowhere(3), "x");
    (void) argv; printf("%g %g %s\n", d, e, p);
    return 0;
}

