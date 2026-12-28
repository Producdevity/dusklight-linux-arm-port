#include "helpers/batch.hpp"

#include "dusk/logging.h"

#include <aurora/dl.hpp>
#include <dolphin/gx/GXEnum.h>

namespace batch {

using Vtx = LeafTemplate::Vtx;

// GX splits a quad into 0 1 2 and 0 2 3. A triangle on its own becomes 0 1 2 2.
static bool join_triangles(Vtx* quad, const Vtx* next) {
    if (!(quad[2] == quad[3])) {
        return false;
    }
    for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
            const Vtx start = quad[i], middle = quad[(i + 1) % 3], end = quad[(i + 2) % 3];
            if (next[j] == start && next[(j + 1) % 3] == end) {
                quad[0] = start;
                quad[1] = middle;
                quad[2] = end;
                quad[3] = next[(j + 2) % 3];
                return true;
            }
        }
    }
    return false;
}

void decode_leaf_template(const u8* dl, u32 size, LeafTemplate& out) {
    out.vtxCount = 0;
    out.posRefCount = 0;
    bool posSeen[256] = {};

    static constexpr GXVtxDescList kLeafDesc[] = {
        {GX_VA_POS, GX_INDEX8},
        {GX_VA_NRM, GX_INDEX8},
        {GX_VA_CLR0, GX_INDEX8},
        {GX_VA_TEX0, GX_INDEX8},
        {GX_VA_NULL, GX_NONE},
    };

    aurora::gx::dl::Reader reader{dl, size, kLeafDesc};
    while (const auto cmd = reader.next()) {
        if (cmd->kind == aurora::gx::dl::Command::Kind::Passthrough) {
            if (cmd->data[0] != GX_NOP) {
                DuskLog.fatal("decode_leaf_template: unexpected opcode {:#x}", cmd->data[0]);
            }
            continue;
        }
        if (cmd->kind != aurora::gx::dl::Command::Kind::Draw) {
            DuskLog.fatal("decode_leaf_template: unexpected pre-optimized draw");
        }

        const auto& draw = cmd->draw;
        bool overflow = false;
        const bool expanded =
            aurora::gx::dl::expand_triangles(draw.prim, draw.vtxCount, [&](u16 i0, u16 i1, u16 i2) {
                Vtx triangle[3];
                for (int i = 0; const u16 elem : {i0, i1, i2}) {
                    Vtx& v = triangle[i++];
                    v.pos = draw.attr_idx(elem, GX_VA_POS);
                    v.nrm = draw.attr_idx(elem, GX_VA_NRM);
                    v.clr = draw.attr_idx(elem, GX_VA_CLR0);
                    v.tex = draw.attr_idx(elem, GX_VA_TEX0);
                    if (!posSeen[v.pos]) {
                        posSeen[v.pos] = true;
                        if (out.posRefCount >= LeafTemplate::kMaxPosRefs) {
                            overflow = true;
                            return;
                        }
                        out.posRefs[out.posRefCount++] = v.pos;
                    }
                }
                if (out.vtxCount != 0 && join_triangles(&out.vtx[out.vtxCount - 4], triangle)) {
                    return;
                }
                if (overflow || out.vtxCount + 4 > LeafTemplate::kMaxVtx) {
                    overflow = true;
                    return;
                }
                for (const int corner : {0, 1, 2, 2}) {
                    out.vtx[out.vtxCount++] = triangle[corner];
                }
            });
        if (!expanded) {
            DuskLog.fatal("decode_leaf_template: untriangulable draw (prim {:#x}, {} verts)",
                static_cast<u32>(draw.prim), draw.vtxCount);
        }
        if (overflow) {
            DuskLog.fatal("decode_leaf_template: template overflow ({} verts, {} positions)",
                out.vtxCount, out.posRefCount);
        }
    }
    if (reader.failed()) {
        DuskLog.fatal("decode_leaf_template: failed to walk display list");
    }
}

}  // namespace batch
