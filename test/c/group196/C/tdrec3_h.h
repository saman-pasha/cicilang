#ifndef SHAPE_H
#define SHAPE_H
typedef struct { float x, y; } Vec2;
typedef struct { Vec2 min, max; int id; } Box, *BoxRef;
typedef union { unsigned rgba; struct { unsigned char r, g, b, a; } c; } Color;
static inline Vec2 vec2(float x, float y) { return (Vec2){ x, y }; }
extern Box unit; int area(const Box *b);
#endif
