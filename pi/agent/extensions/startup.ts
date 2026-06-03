import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { SessionManager } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";
import { readdirSync, existsSync } from "node:fs";
import { homedir } from "node:os";
import { join, basename } from "node:path";

function timeAgo(date: Date): string {
  const seconds = Math.floor((Date.now() - date.getTime()) / 1000);
  if (seconds < 60) return "just now";
  const minutes = Math.floor(seconds / 60);
  if (minutes < 60) return `${minutes}m ago`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `${hours}h ago`;
  const days = Math.floor(hours / 24);
  if (days < 30) return `${days}d ago`;
  const months = Math.floor(days / 30);
  return `${months}mo ago`;
}

function countDirItems(dir: string): number {
  if (!existsSync(dir)) return 0;
  try {
    return readdirSync(dir).filter((f) => !f.startsWith(".")).length;
  } catch {
    return 0;
  }
}

function countExtensions(): number {
  const dir = join(homedir(), ".pi", "agent", "extensions");
  if (!existsSync(dir)) return 0;
  try {
    return readdirSync(dir).filter(
      (f) => f.endsWith(".ts") || f.endsWith(".js")
    ).length;
  } catch {
    return 0;
  }
}

function getContextFiles(): number {
  const candidates = [
    join(homedir(), ".pi", "agent", "context.md"),
    join(homedir(), ".pi", "context.md"),
    join(process.cwd(), ".pi", "context.md"),
  ];
  let count = 0;
  for (const p of candidates) {
    if (existsSync(p)) count++;
  }
  return count || 1;
}

interface StartupData {
  modelName: string;
  provider: string;
  contextFiles: number;
  extensionsCount: number;
  skillsCount: number;
  mcpServers: Array<{ name: string; status: string; tokens: string }>;
  recentSessions: Array<{ name: string; timeAgo: string }>;
  totalTokens: string;
}

async function gatherData(ctx: any): Promise<StartupData> {
  const model = ctx.model;
  const modelName = model?.name || model?.id || "Unknown Model";
  const provider = model?.provider || "unknown";

  const contextUsage = ctx.getContextUsage();
  const totalTokens =
    contextUsage?.tokens != null
      ? `~${contextUsage.tokens.toLocaleString()}`
      : "~0";

  let sessions: Awaited<ReturnType<typeof SessionManager.listAll>> = [];
  try {
    sessions = await SessionManager.listAll();
  } catch {
    // ignore
  }

  const recentSessions = sessions
    .sort((a, b) => b.modified.getTime() - a.modified.getTime())
    .slice(0, 3)
    .map((s) => {
      const name = s.name || basename(s.cwd) || s.id.slice(0, 12);
      return { name, timeAgo: timeAgo(s.modified) };
    });

  return {
    modelName,
    provider,
    contextFiles: getContextFiles(),
    extensionsCount: countExtensions(),
    skillsCount: countDirItems(join(homedir(), ".pi", "agent", "skills")),
    mcpServers: (ctx as any).mcpServers ?? [], // populated by pi config
    recentSessions,
    totalTokens,
  };
}

class StartupComponent {
  private data: StartupData;
  private theme: any;
  private tui: any;
  private onClose: () => void;
  private timer: ReturnType<typeof setInterval> | null = null;
  private secondsLeft = 4;

  constructor(
    tui: any,
    theme: any,
    data: StartupData,
    onClose: () => void
  ) {
    this.tui = tui;
    this.theme = theme;
    this.data = data;
    this.onClose = onClose;
    this.startTimer();
  }

  private startTimer() {
    this.timer = setInterval(() => {
      this.secondsLeft--;
      this.tui.requestRender();
      if (this.secondsLeft <= 0) {
        this.close();
      }
    }, 1000);
  }

  close() {
    if (this.timer) {
      clearInterval(this.timer);
      this.timer = null;
    }
    this.onClose();
  }

  handleInput(_data: string): void {
    this.close();
  }

  invalidate(): void {
    // no cached render state
  }

  private c(color: string, text: string): string {
    return this.theme.fg(color, text);
  }

  private center(text: string, width: number, color?: string): string {
    const s = color ? this.c(color, text) : text;
    const pad = width - visibleWidth(s);
    if (pad <= 0) return truncateToWidth(s, width);
    const left = Math.floor(pad / 2);
    const right = pad - left;
    return " ".repeat(left) + s + " ".repeat(right);
  }

  private renderLogo(width: number): string[] {
    const rawLines = [
      "  ██████╗  ██╗ ",
      "  ██╔══██╗ ██║ ",
      "  ██████╔╝ ██║ ",
      "  ██╔═══╝  ██║ ",
      "  ██║      ██║ ",
      "  ╚═╝      ╚═╝ ",
    ];
    const colors = [
      "accent",
      "mdLink",
      "thinkingMedium",
      "mdCodeBlock",
      "success",
      "warning",
    ];
    return rawLines.map((line, i) => {
      const colored = this.c(colors[i] || "accent", line);
      return this.center(colored, width);
    });
  }

  render(width: number): string[] {
    const boxWidth = Math.min(80, Math.max(52, width - 4));
    const innerWidth = boxWidth - 4; // 2 spaces padding each side

    if (innerWidth < 40) {
      return [this.c("accent", "pi agent — Welcome back!")];
    }

    const leftWidth = Math.max(24, Math.floor(innerWidth * 0.40));
    const rightWidth = innerWidth - leftWidth - 3; // 3-char gap / divider

    // Left column
    const logoLines = this.renderLogo(leftWidth);
    const welcome = this.center("Welcome back!", leftWidth, "text");
    const modelLine1 = this.center(this.data.modelName, leftWidth, "accent");
    const modelLine2 = this.center(this.data.provider, leftWidth, "dim");

    const leftContent: string[] = [
      "",
      welcome,
      "",
      ...logoLines,
      "",
      modelLine1,
      modelLine2,
      "",
    ];

    // Right column
    const tipsHeader = this.c("mdLink", "Tips");
    const tipsLines = [
      "  " + this.c("text", "/ for commands"),
      "  " + this.c("text", "! to run bash"),
      "  " + this.c("text", "Shift+Tab cycle thinking"),
    ];

    const loadedHeader = this.c("success", "Loaded");
    const loadedLines = [
      `  ${this.c("success", "✓")} ${this.data.contextFiles} context file${
        this.data.contextFiles !== 1 ? "s" : ""
      }`,
      `  ${this.c("success", "✓")} ${this.data.extensionsCount} extension${
        this.data.extensionsCount !== 1 ? "s" : ""
      }`,
      `  ${this.c("success", "✓")} ${this.data.skillsCount} skill${
        this.data.skillsCount !== 1 ? "s" : ""
      }`,
    ];

    const mcpLines: string[] = [];
    if (this.data.mcpServers.length > 0) {
      const mcpHeader = this.c("accent", "MCP");
      mcpLines.push(mcpHeader);
      for (const m of this.data.mcpServers) {
        mcpLines.push(
          `  ${this.c("success", "●")} ${this.c("text", m.name)} ${this.c(
            "dim",
            m.status
          )} ${this.c("dim", m.tokens)}`
        );
      }
      mcpLines.push(`  ${this.c("dim", `${this.data.totalTokens} tokens`)}`);
    }

    const recentHeader = this.c("mdLink", "Recent sessions");
    const recentLines: string[] = this.data.recentSessions.length
      ? this.data.recentSessions.map(
          (s) =>
            `  ${this.c("accent", "●")} ${this.c("text", s.name)} ${this.c(
              "dim",
              `(${s.timeAgo})`
            )}`
        )
      : [`  ${this.c("dim", "No recent sessions")}`];

    const rightContent: string[] = [
      "",
      tipsHeader,
      ...tipsLines,
      "",
      loadedHeader,
      ...loadedLines,
      "",
      ...mcpLines,
      "",
      recentHeader,
      ...recentLines,
      "",
    ];

    const maxRows = Math.max(leftContent.length, rightContent.length);
    const bodyLines: string[] = [];
    for (let i = 0; i < maxRows; i++) {
      const left = leftContent[i] || "";
      const right = rightContent[i] || "";
      const leftPadded =
        left + " ".repeat(Math.max(0, leftWidth - visibleWidth(left)));
      const gap = " │ ";
      const combined = leftPadded + gap + right;
      bodyLines.push(truncateToWidth(combined, innerWidth));
    }

    const b = (s: string) => this.c("borderAccent", s);
    const topBorder = b("┌") + b("─".repeat(boxWidth - 2)) + b("┐");
    const sepBorder = b("├") + b("─".repeat(boxWidth - 2)) + b("┤");
    const bottomBorder = b("└") + b("─".repeat(boxWidth - 2)) + b("┘");

    const titleLine = this.center("pi agent", innerWidth, "accent");
    const footerText = `Press any key to continue (${this.secondsLeft}s)`;
    const footerLine = this.center(footerText, innerWidth, "dim");

    const lines: string[] = [];
    lines.push(topBorder);
    lines.push(b("│") + " " + titleLine + " " + b("│"));
    lines.push(sepBorder);
    for (const line of bodyLines) {
      const padded =
        line + " ".repeat(Math.max(0, innerWidth - visibleWidth(line)));
      lines.push(b("│") + " " + padded + " " + b("│"));
    }
    lines.push(sepBorder);
    lines.push(b("│") + " " + footerLine + " " + b("│"));
    lines.push(bottomBorder);

    return lines;
  }
}

export default function (pi: ExtensionAPI) {
  pi.on("session_start", async (_event, ctx) => {
    if (!ctx.hasUI) return;

    const data = await gatherData(ctx);

    await ctx.ui.custom(
      (tui, theme, _kb, done) => {
        const component = new StartupComponent(tui, theme, data, () => {
          done(undefined);
        });
        return {
          render: (w: number) => component.render(w),
          handleInput: (d: string) => component.handleInput(d),
          invalidate: () => component.invalidate(),
        };
      },
      {
        overlay: true,
        overlayOptions: {
          anchor: "center",
          minWidth: 52,
          maxWidth: 82,
          margin: 2,
        },
      }
    );
  });
}
