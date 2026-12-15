/* A LAMBDA THAT NAMES A MEMBER OF A BLOCK'S ANONYMOUS UNION IN A STATEMENT OF SEVERAL LINES (1.6.152): the refusal is at the
   name's own line, as clang++'s */
int main() {
    union { int a; float b; };
    a = 3;
    auto f = [&]() {
        int k = 2;
        return k
            + 1 +
            a;
    };
    return f();
}
