// A LAMBDA THAT NAMES SUCH A MEMBER IN AN UNEVALUATED OPERAND ALONE (1.6.219)
int main() {
    int x = 3;
    union { int i; unsigned char b[4]; };
    i = 9;
    auto mixed = [x] { return x + (int)sizeof(i); };
    return i;
}
