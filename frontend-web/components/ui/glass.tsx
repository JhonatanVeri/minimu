import * as React from "react"
import { cva, type VariantProps } from "class-variance-authority"

import { cn } from "@/lib/utils"

/**
 * Superficies "glass" reutilizables. Las clases `.glass*` viven en
 * app/globals.css (tokens claro/oscuro, fallback sin backdrop-filter,
 * prefers-contrast). Usa `flat` en ítems repetidos de listas largas: es
 * translúcido pero sin blur, para no saturar la GPU.
 */
const glassVariants = cva("text-card-foreground", {
  variants: {
    variant: {
      subtle: "glass-subtle",
      default: "glass",
      strong: "glass-strong",
      flat: "glass-flat",
    },
    radius: {
      md: "rounded-md",
      lg: "rounded-lg",
      xl: "rounded-xl",
    },
    padding: {
      none: "",
      sm: "p-3",
      md: "p-4",
      lg: "p-6",
    },
    interactive: {
      true: "glass-interactive cursor-pointer",
      false: "",
    },
  },
  defaultVariants: {
    variant: "default",
    radius: "lg",
    padding: "md",
    interactive: false,
  },
})

type GlassProps = React.ComponentProps<"div"> & VariantProps<typeof glassVariants>

function GlassCard({
  className,
  variant,
  radius,
  padding,
  interactive,
  ...props
}: GlassProps) {
  return (
    <div
      data-slot="glass-card"
      className={cn(glassVariants({ variant, radius, padding, interactive }), className)}
      {...props}
    />
  )
}

/** Panel grande (secciones, barras laterales, paneles flotantes). */
function GlassPanel({
  className,
  variant = "strong",
  radius = "xl",
  padding = "lg",
  ...props
}: GlassProps) {
  return (
    <div
      data-slot="glass-panel"
      className={cn(glassVariants({ variant, radius, padding }), className)}
      {...props}
    />
  )
}

export { GlassCard, GlassPanel, glassVariants }
