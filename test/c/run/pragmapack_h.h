/* a header that packs its own struct and restores the state its includer had */
#pragma pack(push, 2)
struct ph { char c; double d; };
#pragma pack(pop)
