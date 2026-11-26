# Minimal rewrite example

A typical bloated README opening, followed by the lean version the
procedure produces.

## Bloated (before), ~40 lines of nothing

```markdown
# 🚀 UltraConfig ⚙️

[35 badges]

Welcome to **UltraConfig**! In today's fast-paced development world,
managing configuration is hard. Look no further! Whether you're a beginner
or an expert, UltraConfig is a powerful, blazing-fast, seamless
configuration library for the modern era.

## ✨ Features
* Easy to use
* Very fast
* Robust and secure
* 100% type safe
* Extensible plugin system
* Dark mode
* MIT licensed
* and many more...

## 📚 Table of Contents
1. Introduction
2. Philosophy
...
9. Conclusion

## About Docker
Docker is a tool that containers. ([...])

## Installation
First, make sure you have Node.js >= 16 (Node.js is a JavaScript runtime).
Then clone the repository and ...

## API Reference
[full listing of every exported function]
```

## Lean (after)

```markdown
# UltraConfig

Typed configuration loader for Node.js services. Reads YAML/JSON config,
validates it with a schema, and throws early on shape errors. For when
dotenv files stop scaling.

[CI badge] [npm version badge]

## Install

    npm install ultraconfig

## Usage

    import { loadConfig } from "ultraconfig";
    import { z } from "zod";

    const schema = z.object({ port: z.number().default(3000) });
    const config = loadConfig({ file: "config.yaml", schema });

Server reads `PORT` and `DATABASE_URL`. Overrides via environment are in
[docs/configuration.md](docs/configuration.md).

## License

MIT. See [LICENSE](LICENSE).
```

The lean version answers all five reader questions in under 25 lines.
Everything removed either restated the docs, praised the author, taught
basic knowledge the reader already has, or replaced a link with a dump.
