// Controlli di coerenza del repository: node scripts/validate.mjs
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const errors = [];
const check = (ok, message) => ok || errors.push(message);
const read = (path) => readFileSync(join(root, path), "utf8").replace(/\r\n/g, "\n");
const list = (path) =>
  existsSync(join(root, path)) ? readdirSync(join(root, path), { withFileTypes: true }) : [];
const namePattern = /^[a-z0-9]+(-[a-z0-9]+)*$/;

function json(path) {
  try {
    return JSON.parse(read(path));
  } catch (error) {
    errors.push(`${path}: ${error.message}`);
    return {};
  }
}

// Solo chiavi di primo livello su una riga, sufficienti per name e description.
function frontmatter(path) {
  const match = read(path).match(/^---\n([\s\S]*?)\n---\n/);
  check(match, `${path}: frontmatter mancante`);
  const fields = {};
  for (const line of match?.[1].split("\n") ?? []) {
    const field = line.match(/^([\w-]+):\s*(.*)$/);
    if (field) fields[field[1]] = field[2].trim().replace(/^(["'])(.*)\1$/, "$2");
  }
  return fields;
}

function toml(path) {
  const text = read(path);
  const value = (key) =>
    text.match(new RegExp(`^${key}\\s*=\\s*"""([\\s\\S]*?)"""`, "m"))?.[1] ??
    text.match(new RegExp(`^${key}\\s*=\\s*"(.*)"\\s*$`, "m"))?.[1];
  return {
    name: value("name"),
    description: value("description"),
    developer_instructions: value("developer_instructions"),
  };
}

const portable = json("plugin.json");
const claude = json(".claude-plugin/plugin.json");
const marketplace = json(".claude-plugin/marketplace.json");
const entry = marketplace.plugins?.find((plugin) => plugin.source === "./");

check(
  portable.$schema === "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
  "plugin.json: $schema non valido",
);
check(namePattern.test(portable.name ?? ""), "plugin.json: name non valido");
check(claude.name === portable.name, "Il nome in .claude-plugin/plugin.json differisce da plugin.json");
check(entry?.name === portable.name, 'marketplace.json: manca la voce con source "./" e il nome del plugin');
check(marketplace.name && marketplace.owner?.name, "marketplace.json: name e owner.name sono obbligatori");
check(claude.version === portable.version, "version differisce tra i due plugin.json");

for (const dir of list("skills").filter((item) => item.isDirectory())) {
  const path = `skills/${dir.name}/SKILL.md`;
  if (!existsSync(join(root, path))) {
    errors.push(`${path}: file mancante`);
    continue;
  }
  const { name, description } = frontmatter(path);
  check(namePattern.test(dir.name), `${path}: nome cartella non valido`);
  check(name === dir.name, `${path}: name deve essere "${dir.name}"`);
  check(description, `${path}: description mancante`);
}

const formats = [
  { dir: "agents", suffix: ".md", parse: frontmatter },
  { dir: "com.github.copilot/agents", suffix: ".agent.md", parse: frontmatter },
  { dir: "codex/agents", suffix: ".toml", parse: toml },
];
const agents = new Set(
  formats.flatMap(({ dir, suffix }) =>
    list(dir)
      .filter((item) => item.name.endsWith(suffix))
      .map((item) => item.name.slice(0, -suffix.length)),
  ),
);

for (const agent of agents) {
  const descriptions = new Set();
  for (const { dir, suffix, parse } of formats) {
    const path = `${dir}/${agent}${suffix}`;
    if (!existsSync(join(root, path))) {
      errors.push(`${path}: file mancante`);
      continue;
    }
    const fields = parse(path);
    check(fields.name === agent, `${path}: name deve essere "${agent}"`);
    check(fields.description, `${path}: description mancante`);
    if (suffix === ".toml") check(fields.developer_instructions, `${path}: developer_instructions mancante`);
    descriptions.add(fields.description);
  }
  check(descriptions.size <= 1, `Agent "${agent}": description diversa tra i formati`);
}

const templates = existsSync(join(root, "templates"))
  ? readdirSync(join(root, "templates"), { recursive: true })
  : [];
check(
  !templates.some((file) => file.endsWith("SKILL.md")),
  "templates/: usare SKILL.md.template, altrimenti npx skills lo scopre come skill",
);

if (errors.length) {
  console.error(errors.join("\n"));
  process.exit(1);
}
console.log("OK");
