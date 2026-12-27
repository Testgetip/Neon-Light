package com.example.lowlight;

import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.network.chat.Component;
import java.util.function.BooleanSupplier;

public class NeonScreen extends Screen {
    public NeonScreen() {
        super(Component.literal("NEON LIGHT"));
    }

    @Override
    protected void init() {
        Config c = Lowlight.config;
        add(0, "Neon Glow", () -> c.glow, () -> c.glow = !c.glow);
        add(1, "Vivid Colors", () -> c.colors, () -> c.colors = !c.colors);
        add(2, "Vignette", () -> c.vignette, () -> c.vignette = !c.vignette);
        add(3, "God Rays", () -> c.godRays, () -> c.godRays = !c.godRays);
        addRenderableWidget(Button.builder(Component.literal("Done"), b -> onClose())
                .bounds(width / 2 - 90, height / 4 + 102, 180, 20).build());
    }

    private void add(int row, String name, BooleanSupplier value, Runnable flip) {
        addRenderableWidget(Button.builder(label(name, value), b -> {
            flip.run();
            Lowlight.config.save();
            b.setMessage(label(name, value));
        }).bounds(width / 2 - 90, height / 4 + row * 24, 180, 20).build());
    }

    private Component label(String name, BooleanSupplier value) {
        return Component.literal(name + ": " + (value.getAsBoolean() ? "ON" : "OFF"));
    }

    @Override
    public void render(GuiGraphics g, int mouseX, int mouseY, float delta) {
        super.render(g, mouseX, mouseY, delta);
        float hue = (System.currentTimeMillis() % 3000) / 3000f;
        int rgb = 0xFF000000 | java.awt.Color.HSBtoRGB(hue, 0.7f, 1f);
        g.drawCenteredString(font, title, width / 2, height / 4 - 24, rgb);
    }
}
