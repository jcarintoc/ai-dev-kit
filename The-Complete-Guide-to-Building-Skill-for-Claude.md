The Complete Guide to Building Skills for Claude

## Contents

| Introduction                 | 3   |
| ---------------------------- | --- |
| Fundamentals                 | 4   |
| Planning and design          | 7   |
| Testing and iteration        | 14  |
| Distribution and sharing     | 18  |
| Patterns and troubleshooting | 21  |
| Resources and references     | 28  |

2

## Introduction

A skill is a set of instructions - packaged as a simple folder - that teaches Claude how to handle specific tasks or workflows. Skills are one of the most powerful ways to customize Claude for your specific needs. Instead of re-explaining your preferences, processes, and domain expertise in every conversation, skills let you teach Claude once and benefit every time.

Skills are powerful when you have repeatable workflows: generating frontend designs from specs, conducting research with consistent methodology, creating documents that follow your team's style guide, or orchestrating multi-step processes. They work well with Claude's built-in capabilities like code execution and document creation. For those building MCP integrations, skills add another powerful layer helping turn raw tool access into reliable, optimized workflows.

###### Two Paths Through This Guide

Building standalone skills? Focus on Fundamentals, Planning and Design, and category 1-2. Enhancing an MCP integration? The "Skills + MCP" section and category 3 are for you. Both paths share the same technical requirements, but you choose what's relevant to your use case.

What you'll get out of this guide: By the end, you'll be able to build a functional skill in a single sitting. Expect about 15-30 minutes to build and test your first working skill using the skill-creator.

Let's get started.

This guide covers everything you need to know to build effective skills - from planning and structure to testing and distribution. Whether you're building a skill for yourself, your team, or for the community, you'll find practical patterns and real-world examples throughout.

###### What you'll learn:

- Technical requirements and best practices for skill structure

- Patterns for standalone skills and MCP-enhanced workflows

- Patterns we've seen work well across different use cases

- How to test, iterate, and distribute your skills

###### Who this is for:

- Developers who want Claude to follow specific workflows consistently

- Power users who want Claude to follow specific workflows

- Teams looking to standardize how Claude works across their organization

Chapter 1

# Fundamentals

4

##### Chapter 1

## Fundamentals

#### What is a skill?

A skill is a folder containing:

- SKILL.md (required): Instructions in Markdown with YAML frontmatter

- scripts/ (optional): Executable code (Python, Bash, etc.)

- references/ (optional): Documentation loaded as needed

- assets/ (optional): Templates, fonts, icons used in output

##### Composability

Claude can load multiple skills simultaneously. Your skill should work well alongside others, not assume it's the only capability available.

##### Portability

Skills work identically across Claude.ai, Claude Code, and API. Create a skill once and it works across all surfaces without modification, provided the environment supports any dependencies the skill requires.

#### Core design principles

#### For MCP Builders: Skills + Connectors

##### Progressive Disclosure

Skills use a three-level system:

- First level (YAML frontmatter): Always loaded in Claude's system prompt. Provides just enough information for Claude to know when each skill should be used without loading all of it into context.

- Second level (SKILL.md body): Loaded when Claude thinks the skill is relevant to the current task. Contains the full instructions and guidance.

- Third level (Linked files): Additional files bundled within the skill directory that Claude can choose to navigate and discover only as needed.

This progressive disclosure minimizes token usage while maintaining specialized expertise.

- 💡 _Building standalone skills without MCP? Skip to Planning and Design - you can always return here later._

If you already have a working MCP server, you've done the hard part. Skills are the knowledge layer on top - capturing the workflows and best practices you already know, so Claude can apply them consistently.

#### The kitchen analogy

MCP provides the professional kitchen: access to tools, ingredients, and equipment.

Skills provide the recipes: step-by-step instructions on how to create something valuable.

5

Together, they enable users to accomplish complex tasks without needing to figure out every step themselves.

How they work together:

| MCP (Connectivity)                      | Skills (Knowledge)                     |
| --------------------------------------- | -------------------------------------- |
| Connects Claude to your service         | Teaches Claude how to use your service |
| (Notion, Asana, Linear, etc.)           | effectively                            |
| Provides real-time data access and tool | Captures workflows and best practices  |
| invocation                              |                                        |
| What Claude can do                      | How Claude should do it                |

#### Why this matters for your MCP users

##### Without skills:

- Users connect your MCP but don't know what to do next

- Support tickets asking "how do I do X with your integration"

- Each conversation starts from scratch

- Inconsistent results because users prompt differently each time

- Users blame your connector when the real issue is workflow guidance

##### With skills:

- Pre-built workflows activate automatically when needed

- Consistent, reliable tool usage

- Best practices embedded in every interaction

- Lower learning curve for your integration

6

Chapter 2

# Planning and design

7

##### Chapter 2

## Planning and design

#### Start with use cases

Before writing any code, identify 2-3 concrete use cases your skill should enable.

##### Good use case definition:

```
Use Case: Project Sprint Planning
```

```
Trigger: User says "help me plan this sprint" or "create
sprint tasks"
Steps:
```

#### Common skill use case categories

At Anthropic, we’ve observed three common use cases:

##### Category 1: Document & Asset Creation

Used for: Creating consistent, high-quality output including documents, presentations, apps, designs, code, etc.

_Real example:_ <u>frontend-design skill (also see skills for docx, pptx, xlsx, and ppt)</u>

`1. Fetch current project status from Linear (via MCP)`

`2. Analyze team velocity and capacity`

`3. Suggest task prioritization`

`4. Create tasks in Linear with proper labels and estimates`

"Create distinctive, production-grade frontend interfaces with high design quality. Use when building web components, pages, artifacts, posters, or applications."

```
Result: Fully planned sprint with tasks created
```

###### Key techniques:

- Embedded style guides and brand standards

##### Ask yourself:

- What does a user want to accomplish?

- What multi-step workflows does this require?
  - Template structures for consistent output

  - Quality checklists before finalizing

  - No external tools required - uses Claude's built-in capabilities

- Which tools are needed (built-in or MCP?)

- What domain knowledge or best practices should be embedded?

8

##### Category 2: Workflow Automation

Used for: Multi-step processes that benefit from consistent methodology, including coordination across multiple MCP servers.

_Real example:_ <u>skill-creator skill</u>

"Interactive guide for creating new skills. Walks the user through use case definition, frontmatter generation, instruction writing, and validation."

###### Key techniques:

- Step-by-step workflow with validation gates

- Templates for common structures

- Built-in review and improvement suggestions

- Iterative refinement loops

##### Category 3: MCP Enhancement

Used for: Workflow guidance to enhance the tool access an MCP server provides.

#### Define success criteria

##### How will you know your skill is working?

These are aspirational targets - rough benchmarks rather than precise thresholds. Aim for rigor but accept that there will be an element of vibes-based assessment. We are actively developing more robust measurement guidance and tooling.

##### Quantitative metrics:

- Skill triggers on 90% of relevant queries

- _How to measure:_ Run 10-20 test queries that should trigger your skill. Track how many times it loads automatically vs. requires explicit invocation.

- Completes workflow in X tool calls

- _How to measure:_ Compare the same task with and without the skill enabled. Count tool calls and total tokens consumed.

- 0 failed API calls per workflow

- _How to measure:_ Monitor MCP server logs during test runs. Track retry rates and error codes.

###### _Real example:_ <u>sentry-code-review skill (from Sentry)</u>

##### Qualitative metrics:

"Automatically analyzes and fixes detected bugs in GitHub Pull Requests using Sentry's error monitoring data via their MCP server."

- Users don't need to prompt Claude about next steps

- _How to assess:_ During testing, note how often you need to redirect or clarify. Ask beta users for feedback.

###### Key techniques:

- Coordinates multiple MCP calls in sequence

- Embeds domain expertise

- Provides context users would otherwise need to specify

- Error handling for common MCP issues

- Workflows complete without user correction

- _How to assess:_ Run the same request 3-5 times. Compare outputs for structural consistency and quality.

- Consistent results across sessions

- _How to assess:_ Can a new user accomplish the task on first try with minimal guidance?

9

#### Technical requirements

##### File structure

`your-skill-name/` ├── SKILL.md # Required - main skill file

##### YAML frontmatter: The most important part

The YAML frontmatter is how Claude decides whether to load your skill. Get this right.

###### Minimal required format

├── scripts/ # Optional - executable code

- │ ├── process_data.py # Example

- │ └── validate.sh # Example ├── references/ # Optional - documentation

- │ ├── api-guide.md # Example

- │ └── examples/ # Example

--- `name: your-skill-name description: What it does. Use when user asks to [specific phrases].` ---

└── assets/ # Optional - templates, etc.

└── report-template.md # Example

That's all you need to start.

##### Critical rules

##### Field requirements

name (required):

###### SKILL.md naming:

- Must be exactly SKILL.md (case-sensitive)

- No variations accepted (SKILL.MD, skill.md, etc.)

- kebab-case only

- No spaces or capitals

- Should match folder name

###### Skill folder naming:

- Use kebab-case: `notion-project-setup` ✅

- No spaces: `Notion Project Setup` ❌

- No underscores: `notion_project_setup` ❌

- No capitals: `NotionProjectSetup` ❌

description (required):

- MUST include BOTH:

- What the skill does

- When to use it (trigger conditions)

- Under 1024 characters

- No XML tags ( `<` or `>` )

###### No README.md:

- Don't include README.md inside your skill folder
  - Include specific tasks users might say

  - Mention file types if relevant

- All documentation goes in SKILL.md or references/

- Note: when distributing via GitHub, you'll still want a repo-level README for human users — see Distribution and Sharing.

10

license (optional):

#### Writing effective skills

- Use if making skill open source

- Common: MIT, Apache-2.0

compatibility (optional)

- 1-500 characters

- Indicates environment requirements: e.g. intended product, required system packages, network access needs, etc.

##### The description field

According to Anthropic's engineering blog: "This metadata...provides just enough information for Claude to know when each skill should be used without loading all of it into context." This is the first level of progressive disclosure.

Structure:

metadata (optional):

[What it does] + [When to use it] + [Key capabilities]

- Any custom key-value pairs

- Suggested: author, version, mcp-server

_• Example:_ `yaml metadata: author: ProjectHub version: 1.0.0 mcp-server: projecthub `

##### Security restrictions

###### Forbidden in frontmatter:

- XML angle brackets (< >)

- Skills with "claude" or "anthropic" in name (reserved)

Why: Frontmatter appears in Claude's system prompt. Malicious content could inject instructions.

Examples of good descriptions:

# Good - specific and actionable `description: Analyzes Figma design files and generates developer handoff documentation. Use when user uploads .fig` files, asks for "design specs", "component documentation", or `"design-to-code handoff".`

# Good - includes trigger phrases `description: Manages Linear project workflows including sprint` planning, task creation, and status tracking. Use when user mentions "sprint", "Linear tasks", "project planning", or asks `to "create tickets".`

# Good - clear value proposition description: End-to-end customer onboarding workflow for PayFlow. Handles account creation, payment setup, and `subscription management. Use when user says "onboard new` customer", "set up subscription", or "create PayFlow account".

11

###### Examples of bad descriptions:

Example:

# Too vague

```
description: Helps with projects.
```

```bash python scripts/fetch_data.py --project-id PROJECT_ID Expected output: [describe what success looks like]

# Missing triggers

```

description: Creates sophisticated multi-page documentation
systems.

```

# Too technical, no user triggers description: Implements the Project entity model with `hierarchical relationships.`

(Add more steps as needed)

#### Examples

Example 1: [common scenario]

User says: "Set up a new marketing campaign"

##### Writing the main instructions

After the frontmatter, write the actual instructions in Markdown.

Actions:

1. Fetch existing campaigns via MCP

2. Create new campaign with provided parameters

###### Recommended structure:

Result: Campaign created with confirmation link

_Adapt this template for your skill. Replace bracketed sections with your specific content._

--- `name: your-skill` description: [--.] ---

# Your Skill Name

-# Instructions --# Step 1: [First Major Step] Clear explanation of what happens.

(Add more examples as needed)

#### Troubleshooting

Error: [Common error message]

Cause: [Why it happens]

Solution: [How to fix]

(Add more error cases as needed)

12

##### Best Practices for Instructions

###### Be Specific and Actionable

###### ✅ Good:

###### Reference bundled resources clearly

Before writing queries, consult `references/api-patterns.md for:`

- `Rate limiting guidance`

- `Pagination patterns`

Run `python scripts/validate.py --input {filename}` to check `data format.`

- Error codes and handling

If validation fails, common issues include:

- Missing required fields (add them to the CSV)

###### Use progressive disclosure

- Invalid date formats (use YYYY-MM-DD)

###### ❌ Bad:

Keep SKILL.md focused on core instructions. Move detailed documentation to ``references/`` and link to it. (See Core Design Principles for how the threelevel system works.)

Validate the data before proceeding.

###### Include error handling

-# Common Issues

--# MCP Connection Failed

If you see "Connection refused":

1. Verify MCP server is running: Check Settings > Extensions

2. Confirm API key is valid

3. Try reconnecting: Settings > Extensions > [Your Service] > `Reconnect`

13



Chapter 3

# Testing and iteration

14

##### Chapter 3

## Testing and iteration

Skills can be tested at varying levels of rigor depending on your needs:

- Manual testing in Claude.ai - Run queries directly and observe behavior. Fast iteration, no setup required.

- Scripted testing in Claude Code - Automate test cases for repeatable validation across changes.

- Programmatic testing via skills API - Build evaluation suites that run systematically against defined test sets.

Choose the approach that matches your quality requirements and the visibility of your skill. A skill used internally by a small team has different testing needs than one deployed to thousands of enterprise users.

###### Pro Tip: Iterate on a single task before expanding

#### Recommended Testing Approach

Based on early experience, effective skills testing typically covers three areas:

##### 1. Triggering tests

Goal: Ensure your skill loads at the right times.

###### Test cases:

- ✅ Triggers on obvious tasks

- ✅ Triggers on paraphrased requests

- ❌ Doesn't trigger on unrelated topics

###### Example test suite:

###### `Should trigger:`

We’ve found that the most effective skill creators iterate on a single challenging task until Claude succeeds, then extract the winning approach into a skill. This leverages Claude’s in-context learning and provides faster signal than broad testing. Once you have a working foundation, expand to multiple test cases for coverage.

- `"Help me set up a new ProjectHub workspace"`

- "I need to create a project in ProjectHub"

- "Initialize a ProjectHub project for Q4 planning"

###### Should NOT trigger:

- `"What's the weather in San Francisco?"`

- `"Help me write Python code"`

- `"Create a spreadsheet" (unless ProjectHub skill handles sheets)`

15

##### 2. Functional tests

```

With skill:

```

Goal: Verify the skill produces correct outputs.

- Automatic workflow execution

- 2 clarifying questions only

###### Test cases:

- Valid outputs generated

   - 0 failed API calls

   - 6,000 tokens consumed

- API calls succeed

- Error handling works

- Edge cases covered

###### Example:

`Test: Create project with 5 tasks` Given: Project name "Q4 Planning", 5 task descriptions When: Skill executes workflow `Then:`

- `Project created in ProjectHub`

- `5 tasks created with correct properties`

- `All tasks linked to project`

- No API errors

#### Using the skill-creator skill

The `skill-creator` skill - available in Claude.ai via plugin directory or download for Claude Code - can help you build and iterate on skills. If you have an MCP server and know your top 2–3 workflows, you can build and test a functional skill in a single sitting - often in 15–30 minutes.

###### Creating skills:

- Generate skills from natural language descriptions

- Produce properly formatted SKILL.md with frontmatter

- Suggest trigger phrases and structure

###### Reviewing skills:

##### 3. Performance comparison

Goal: Prove the skill improves results vs. baseline.

- Flag common issues (vague descriptions, missing triggers, structural problems)

- Identify potential over/under-triggering risks

- Suggest test cases based on the skill's stated purpose

Use the metrics from Define Success Criteria. Here's what a comparison might look like.

Baseline comparison:

```

Without skill:

```

- `User provides instructions each time`

###### Iterative improvement:

   - After using your skill and encountering edge cases or failures, bring those examples back to skill-creator

   - Example: "Use the issues & solution identified in this chat to improve how the skill handles [specific edge case]"

- `15 back-and-forth messages`

- 3 failed API calls requiring retry

- 12,000 tokens consumed

16

###### To use:

Execution issues:

- Inconsistent results

```

"Use the skill-creator skill to help me build a skill for

```

- API call failures

```

[your use case]"

```

- User corrections needed

_Note: skill-creator helps you design and refine skills but does not execute automated test suites or produce quantitative evaluation results._

Solution: Improve instructions, add error handling

#### Iteration based on feedback

Skills are living documents. Plan to iterate based on:

###### Undertriggering signals:

- Skill doesn't load when it should

- Users manually enabling it

- Support questions about when to use it

Solution: Add more detail and nuance to the description - this may include keywords particularly for technical terms

###### Overtriggering signals:

- Skill loads for irrelevant queries

- Users disabling it

- Confusion about purpose

Solution: Add negative triggers, be more specific

17

Chapter 4



# Distribution and sharing

18

##### Chapter 4

## Distribution and sharing

Skills make your MCP integration more complete. As users compare connectors, those with skills offer a faster path to value, giving you an edge over MCP-only alternatives.

#### Current distribution model (January 2026)

##### How individual users get skills:

#### Using skills via API

For programmatic use cases - such as building applications, agents, or automated workflows that leverage skills - the API provides direct control over skill management and execution.

##### Key capabilities:

   - ``/v1/skills`` endpoint for listing and managing skills

1. Download the skill folder

   - Add skills to Messages API requests via the ``container.skills`` parameter

2. Zip the folder (if needed)

   - Version control and management through the Claude Console

3. Upload to Claude.ai via Settings > Capabilities > Skills

   - Works with the Claude Agent SDK for building custom agents

4. Or place in Claude Code skills directory

##### When to use skills via the API vs. Claude.ai:

##### Organization-level skills:

- Admins can deploy skills workspace-wide (shipped December 18, 2025)

- Automatic updates

- Centralized management

#### An open standard

We've published Agent Skills as an open standard. Like MCP, we believe skills should be portable across tools and platforms - the same skill should work whether you're using Claude or other AI platforms. That said, some skills are designed to take full advantage of a specific platform's capabilities; authors can note this in the skill's `compatibility` field. We've been collaborating with members of the ecosystem on the standard, and we're excited by early adoption.

|Use Case|Best Surface|
|---|---|
|End users interacting with skills directly|Claude.ai / Claude Code|
|Manual testing and iteration during development|Claude.ai / Claude Code|
|Individual, ad-hoc workflows|Claude.ai / Claude Code|
|Applications using skills programmatically|API|
|Production deployments at scale|API|
|Automated pipelines and agent systems|API|



19

Note: Skills in the API require the Code Execution Tool beta, which provides the secure environment skills need to run.

For implementation details, see:

   - `Select the skill folder (zipped)`

   3. Enable the `skill:`

   - Toggle on the [Your Service] `skill`

- <u>Skills API Quickstart</u>

- <u>Create Custom skills</u>

- <u>Skills in the Agent SDK</u>

#### Recommended approach today

Start by hosting your skill on GitHub with a public repo, clear README (for human visitors — this is separate from your skill folder, which should not contain a README.md), and example usage with screenshots. Then add a section to your MCP documentation that links to the skill, explains why using both together is valuable, and provides a quick-start guide.

##### 1. Host on GitHub

- Ensure your MCP server is connected

`4. Test:`

- Ask Claude: "Set up a new project in [Your Service]"

#### Positioning your skill

How you describe your skill determines whether users understand its value and actually try it. When writing about your skill—in your README, documentation, or marketing - keep these principles in mind.

##### Focus on outcomes, not features:

###### ✅ Good:

- Public repo for open-source skills

- Clear README with installation instructions

- Example usage and screenshots

`"The ProjectHub skill enables teams to set up complete project` workspaces in seconds — including pages, databases, and templates — instead of spending 30 minutes on manual setup."

##### 2. Document in Your MCP Repo

- Link to skills from MCP documentation

- Explain the value of using both together

- Provide quick-start guide

##### 3. Create an Installation Guide

###### ❌ Bad:

- `"The ProjectHub skill` is a folder containing YAML frontmatter `and Markdown instructions that calls our MCP server tools."`

-# Installing the [Your Service] `skill`

1. Download the `skill:`

###### Highlight the MCP + skills story:

- Clone repo: `git clone https:-/github.com/yourcompany/ `skills``

- Or download ZIP from Releases

2. Install in Claude:

   - "Our MCP server gives Claude access to your Linear projects. Our `skills teach Claude your team's sprint planning workflow.` Together, they enable AI-powered project management."

- Open Claude.ai > Settings > `skills`

- `Click "Upload skill"`

20



Chapter 5

# Patterns and troubleshooting

21

##### Chapter 5

## Patterns and troubleshooting

These patterns emerged from skills created by early adopters and internal teams. They represent common approaches we've seen work well, not prescriptive templates.

#### Pattern 1: Sequential workflow orchestration

Use when: Your users need multi-step processes in a specific order.

##### Choosing your approach: Problem-first vs. tool-first

Example structure:

Think of it like Home Depot. You might walk in with a problem - "I need to fix a kitchen cabinet" - and an employee points you to the right tools. Or you might pick out a new drill and ask how to use it for your specific job.

Skills work the same way:

- Problem-first: "I need to set up a project workspace" → Your skill orchestrates the right MCP calls in the right sequence. Users describe outcomes; the skill handles the tools.

- Tool-first: "I have Notion MCP connected" → Your skill teaches Claude the optimal workflows and best practices. Users have access; the skill provides expertise.

Most skills lean one direction. Knowing which framing fits your use case helps you choose the right pattern below.

-# Workflow: Onboard New Customer --# Step 1: Create Account `Call MCP tool: `create_customer`` Parameters: name, email, company

--# Step 2: Setup Payment `Call MCP tool: `setup_payment_method` Wait for: payment method verification` --# Step 3: Create Subscription `Call MCP tool: `create_subscription`` Parameters: plan_id, customer_id (from Step 1)

--# Step 4: Send Welcome Email `Call MCP tool: `send_email` Template: welcome_email_template`

###### Key techniques:

- Explicit step ordering

- Dependencies between steps

- Validation at each stage

- Rollback instructions for failures

22

#### Pattern 2: Multi-MCP coordination

Use when: Workflows span multiple services.

Example: Design-to-development handoff

--# Phase 1: Design Export (Figma MCP)

#### Pattern 3: Iterative refinement

Use when: Output quality improves with iteration.

Example: Report generation

-# Iterative Report Creation

1. Export design assets from Figma

2. Generate design specifications

`3. Create asset manifest`

- --# Initial Draft

`1. Fetch data via MCP`

2. Generate first draft report

--# Phase 2: Asset Storage (Drive MCP)

   `3. Save to temporary file`

1. Create project folder in Drive

`2. Upload all assets`

3. Generate shareable links

--# Quality Check

`1. Run validation script: `scripts/check_report.py``

2. Identify issues:

--# Phase 3: Task Creation (Linear MCP)

`1. Create development tasks`

`2. Attach asset links to tasks`

   - `Missing sections`

   - Inconsistent formatting

   - Data validation errors

`3. Assign to engineering team`

###### --# Refinement Loop

--# Phase 4: Notification (Slack MCP)

1. Post handoff summary to #engineering

2. Include asset links and task references

`1. Address each identified issue`

`2. Regenerate affected sections`

`3. Re-validate`

4. Repeat until quality threshold met

###### Key techniques:

- Clear phase separation

- Data passing between MCPs

###### --# Finalization

   `1. Apply final formatting`

   2. Generate summary

   `3. Save final version`

- Validation before moving to next phase

- Centralized error handling

###### Key techniques:

- Explicit quality criteria

- Iterative improvement

- Validation scripts

- Know when to stop iterating

23

#### Pattern 4: Context-aware tool selection

Use when: Same outcome, different tools depending on context.

Example: File storage

###### -# Smart File Storage

###### --# Decision Tree

`1. Check file type and size`

2. Determine best storage location:

- Large files (>10MB): Use cloud storage MCP

- Collaborative docs: Use Notion/Docs MCP

- Code files: Use GitHub MCP

- `Temporary files: Use local storage`

###### --# Execute Storage

```

Based on decision:

```

- `Call appropriate MCP tool`

- `Apply service-specific metadata`

- Generate access link

#### Pattern 5: Domain-specific intelligence

Use when: Your skill adds specialized knowledge beyond tool access.

Example: Financial compliance

- -# Payment Processing with Compliance

- --# Before Processing (Compliance Check)

`1. Fetch transaction details via MCP`

`2. Apply compliance rules:`

- `Check sanctions lists`

- Verify jurisdiction allowances

- `Assess risk level`

3. Document compliance decision

###### --# Processing

IF compliance passed:

- `Call payment processing MCP tool`

- `Apply appropriate fraud checks`

- `Process transaction`

ELSE:

--# Provide Context to User

Explain why that storage was chosen

- `Flag for review`

- `Create compliance case`

###### --# Audit Trail

###### Key techniques:

- Clear decision criteria

   - `Log all compliance checks`

   - `Record processing decisions`

   - Generate audit report

- Fallback options

- Transparency about choices

###### Key techniques:

- Domain expertise embedded in logic

- Compliance before action

- Comprehensive documentation

- Clear governance

24

#### Troubleshooting

##### Skill won't upload

Error: "Could not find SKILL.md in uploaded folder"

# Wrong `name: My Cool Skill` # Correct `name: my-cool-skill`

Cause: File not named exactly SKILL.md

###### Solution:

- Rename to SKILL.md (case-sensitive)

- Verify with: ls -la should show SKILL.md

Error: "Invalid frontmatter"

Cause: YAML formatting issue

Common mistakes:

##### Skill doesn't trigger

Symptom: Skill never loads automatically

Fix:

Revise your description field. See The Description Field for good/bad examples.

###### Quick checklist:

- Is it too generic? ("Helps with projects" won't work)

# Wrong - missing delimiters `name: my-skill` description: Does things

# Wrong - unclosed quotes `name: my-skill` description: "Does things

# Correct --- `name: my-skill` description: Does things ---

- Does it include trigger phrases users would actually say?

- Does it mention relevant file types if applicable?

###### Debugging approach:

Ask Claude: "When would you use the [skill name] skill?" Claude will quote the description back. Adjust based on what's missing.

##### Skill triggers too often

Symptom: Skill loads for unrelated queries

Solutions:

1. Add negative triggers

Error: "Invalid skill name"

Cause: Name has spaces or capitals

description: Advanced data analysis for CSV files. Use for statistical modeling, regression, clustering. Do NOT use for simple data exploration (use data-viz `skill instead).`

25

###### 2. Be more specific

# Too broad

```

description: Processes documents

```

###### # More specific

description: Processes PDF legal documents for contract review

##### Instructions not followed

Symptom: Skill loads but Claude doesn't follow instructions

###### Common causes:

1. Instructions too verbose

- Keep instructions concise

- Use bullet points and numbered lists

- Move detailed reference to separate files

###### 3. Clarify scope

###### 2. Instructions buried

- Put critical instructions at the top

`description: PayFlow payment processing for e-commerce. Use` specifically for online payment workflows, not for general financial queries.

- Use ## Important or ## Critical headers

- Repeat key points if needed

3. Ambiguous language

###### # Bad

##### MCP connection issues

Symptom: Skill loads but MCP calls fail

###### Checklist:

```

Make sure to validate things properly

```

###### # Good

CRITICAL: Before calling create_project, verify:

   - `Project name is non-empty`

1. Verify MCP server is connected

- Claude.ai: Settings > Extensions > [Your Service]

   - `At least one team member assigned`

   - `Start date is not in the past`

- Should show "Connected" status

###### 2. Check authentication

- API keys valid and not expired

- Proper permissions/scopes granted

- OAuth tokens refreshed

###### 3. Test MCP independently

Advanced technique: For critical validations, consider bundling a script that performs the checks programmatically rather than relying on language instructions. Code is deterministic; language interpretation isn't. See the Office <u>skills for examples of this pattern.</u>

   4. Model "laziness" Add explicit encouragement:

- Ask Claude to call MCP directly (without skill)

- "Use [Service] MCP to fetch my projects"

- If this fails, issue is MCP not skill

###### 4. Verify tool names

- Skill references correct MCP tool names

###### -# Performance Notes

   - `Take your time to do this thoroughly`

   - Quality is more important than speed

   - Do not skip validation steps

- Check MCP server documentation

- Tool names are case-sensitive

Note: Adding this to user prompts is more effective than in SKILL.md

26

##### Large context issues

Symptom: Skill seems slow or responses degraded

Causes:

- Skill content too large

- Too many skills enabled simultaneously

- All content loaded instead of progressive disclosure

Solutions:

1. Optimize SKILL.md size

- Move detailed docs to references/

- Link to references instead of inline

- Keep SKILL.md under 5,000 words

2. Reduce enabled skills

- Evaluate if you have more than 20 - 50 skills enabled simultaneously

- Recommend selective enablement

- Consider skill "packs" for related capabilities

27



Chapter 6

# Resources and references

28

##### Chapter 6

## Resources and references

If you're building your first skill, start with the Best Practices Guide, then reference the API docs as needed.

#### Tools and Utilities

skill-creator skill:

#### Official Documentation

Anthropic Resources:

   - Built into Claude.ai and available for Claude Code

   - Can generate skills from descriptions

   - Reviews and provides recommendations

- <u>Best Practices Guide</u>

   - Use: "Help me build a skill using skill-creator"

- <u>Skills Documentation</u>

- <u>API Reference</u>

- <u>MCP Documentation</u>

##### Blog Posts:

- <u>Introducing Agent Skills</u>

##### Validation:

- skill-creator can assess your skills

- Ask: "Review this skill and suggest improvements"

#### Getting Support

- <u>Engineering Blog: Equipping Agents for the Real World</u>

- <u>Skills Explained</u>

- <u>How to Create Skills for Claude</u>

- <u>Building Skills for Claude Code</u>

- <u>Improving Frontend Design through Skills</u>

#### Example skills

##### For Technical Questions:

- General questions: Community forums at the Claude Developers Discord

##### For Bug Reports:

- GitHub Issues: anthropics/skills/issues

- Include: Skill name, error message, steps to reproduce

##### Public skills repository:

- GitHub: anthropics/skills

- Contains Anthropic-created skills you can customize

29

## Reference A: Quick checklist

Use this checklist to validate your skill before and after upload. If you want a faster start, use the skill-creator skill to generate your first draft, then run through this list to make sure you haven't missed anything.

#### Before upload

Tested triggering on obvious tasks

Tested triggering on paraphrased requests Verified doesn't trigger on unrelated topics Functional tests pass

Tool integration works (if applicable)

Compressed as .zip file

#### Before you start

- Identified 2-3 concrete use cases

Tools identified (built-in or MCP)

Reviewed this guide and example skills

- Planned folder structure

#### After upload

Test in real conversations

Monitor for under/over-triggering

Collect user feedback

Iterate on description and instructions

#### During development

Update version in metadata

Folder named in kebab-case

SKILL.md file exists (exact spelling)

YAML frontmatter has --- delimiters

- name field: kebab-case, no spaces, no capitals

- description includes WHAT and WHEN

No XML tags (< >) anywhere

- Instructions are clear and actionable

- Error handling included

Examples provided

- References clearly linked

30

### Reference B: YAML frontmatter

#### Security notes

##### Allowed:

- Any standard YAML types (strings, numbers, booleans, lists, objects)

#### Required fields

--- `name: skill-name-in-kebab-case` description: What it does and when to use it. Include specific `trigger phrases.` ---

- Custom metadata fields

- Long descriptions (up to 1024 characters)

##### Forbidden:

- XML angle brackets (< >) - security restriction

- Code execution in YAML (uses safe YAML parsing)

- Skills named with "claude" or "anthropic" prefix (reserved)

#### All optional fields

`name: skill-name` description: [required description] license: MIT # Optional: License for open-source allowed-tools: "Bash(python:*) Bash(npm:*) WebFetch" # Optional: `Restrict tool access` metadata: # Optional: Custom fields `author: Company Name` version: 1.0.0 `mcp-server: server-name category: productivity` tags: [project-management, automation] documentation: https:-/example.com/docs support: support@example.com

31

### Reference C: Complete skill examples

For full, production-ready skills demonstrating the patterns in this guide:

- Document Skills - PDF, DOCX, PPTX, XLSX creation

- <u>Example Skills - Various workflow patterns</u>

- <u>Partner Skills Directory - View skills from various partners such as Asana,</u> Atlassian, Canva, Figma, Sentry, Zapier, and more

These repositories stay up-to-date and include additional examples beyond what's covered here. Clone them, modify them for your use case, and use them as templates.

32



<!-- Start of picture text -->
Claude<br><!-- End of picture text -->

claude.ai

```
