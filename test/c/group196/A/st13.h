static const unsigned char e[] = {
#embed "e.txt"
};
#pragma weak named = target
#pragma pack(push, 1)
struct hs { char c; double d; };
