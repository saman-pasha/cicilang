namespace n { void main(int) {} } struct S { void main(float); static int k; }; template <class T> struct Q { T main; };
auto main(int argc, char *const *argv, char **) -> int { n::main(1); return argc; }
