/* Its own PT_NOTE entry, which elf_spare_phdr.py turns into the PT_NULL symgen embeds into. */
__asm__(".pushsection .note.dusk.spare, \"a\", %note\n"
        ".balign 8\n"
        ".long 5, 0, 1\n"
        ".asciz \"DUSK\"\n"
        ".balign 8\n"
        ".popsection\n");
