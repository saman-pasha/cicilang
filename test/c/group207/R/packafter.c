struct Y9 { char c; } const __attribute__((packed));
struct Y8 { char c; } __attribute__((packed)) const;
struct Y7 { char c; } static __attribute__((packed, unused));
struct Y6 { char c; } __attribute__((packed));
struct Y5 { char c; } const __attribute__((packed)) y5;
struct Y4 { char c; } const y4 __attribute__((packed));
int main(void) { return 0; }
