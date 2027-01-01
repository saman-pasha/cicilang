// A LAMBDA THAT NAMES A MEMBER OF A BLOCK'S ANONYMOUS UNION UNDER A CAPTURE-DEFAULT (1.6.132; [expr.prim.lambda.capture]/8): the
// union's object has no name, so nothing captures it; refused in clang++'s words. It built
int main() {
    union { int i; unsigned char b[4]; };
    i = 5;
    auto f = [=] { return i + 1; };
    return f();
}
