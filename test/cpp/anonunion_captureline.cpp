/* A LAMBDA THAT NAMES A MEMBER OF A BLOCK'S ANONYMOUS UNION (1.6.132): the refusal is at the line of the use, as clang++'s,
   and an unevaluated operand uses nothing */
int main() {
    union { int i; unsigned char b[4]; };
    i = 5;
    auto f = [&] {
        int k = (int)sizeof(i);
        return k + i;
    };
    return f();
}
