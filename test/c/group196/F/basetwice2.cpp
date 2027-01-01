struct A {}; typedef A T; struct B : A, public T {}; int main() { return 0; }
