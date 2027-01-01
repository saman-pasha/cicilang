#pragma pack(1)
struct A { char c; int b : 3 __attribute__((aligned(8))); char d; }; 
#pragma pack()
struct __attribute__((packed)) D { char c; int b : 9 __attribute__((aligned(2))); char e; }; int main(void) { return sizeof(struct A) * 10 + _Alignof(struct A) + sizeof(struct D) + _Alignof(struct D); }
