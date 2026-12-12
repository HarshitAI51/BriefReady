import json
import os
import sqlite3
import uuid
from contextlib import contextmanager
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterator

DEFAULT_DB_PATH = Path(__file__).resolve().parents[2] / "briefready.db"


def get_db_path() -> Path:
    custom = os.getenv("BRIEFREADY_DB_PATH")
    if custom:
        return Path(custom)
    return DEFAULT_DB_PATH


@contextmanager
def get_connection() -> Iterator[sqlite3.Connection]:
    db_path = get_db_path()
    db_path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(str(db_path), check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def init_db() -> None:
    with get_connection() as conn:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS projects (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                project_type TEXT NOT NULL DEFAULT 'Web App',
                client_name TEXT NOT NULL,
                client_email TEXT NOT NULL DEFAULT '',
                client_company TEXT NOT NULL DEFAULT '',
                deadline TEXT NOT NULL DEFAULT '',
                budget TEXT NOT NULL DEFAULT '',
                client_request TEXT NOT NULL,
                special_notes TEXT NOT NULL DEFAULT '',
                share_token TEXT UNIQUE NOT NULL,
                link_status TEXT NOT NULL DEFAULT 'draft',
                clarity_score INTEGER NOT NULL DEFAULT 0,
                ai_summary TEXT NOT NULL DEFAULT '',
                analysis_json TEXT NOT NULL DEFAULT '{}',
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                submitted_at TEXT DEFAULT NULL
            );

            CREATE TABLE IF NOT EXISTS questions (
                id TEXT PRIMARY KEY,
                project_id TEXT NOT NULL,
                question_text TEXT NOT NULL,
                question_type TEXT NOT NULL DEFAULT 'text',
                options_json TEXT NOT NULL DEFAULT '[]',
                is_required INTEGER NOT NULL DEFAULT 1,
                image_url TEXT NOT NULL DEFAULT '',
                image_caption TEXT NOT NULL DEFAULT '',
                developer_note TEXT NOT NULL DEFAULT '',
                ai_generated INTEGER NOT NULL DEFAULT 0,
                order_index INTEGER NOT NULL DEFAULT 0,
                client_answer_json TEXT NOT NULL DEFAULT 'null',
                client_agreed INTEGER DEFAULT NULL,
                client_comment TEXT NOT NULL DEFAULT '',
                answered_at TEXT DEFAULT NULL,
                created_at TEXT NOT NULL,
                FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
            );

            CREATE INDEX IF NOT EXISTS idx_projects_share_token ON projects(share_token);
            CREATE INDEX IF NOT EXISTS idx_questions_project_id ON questions(project_id);
            """
        )

        # Seed a realistic demo project when DB is brand new
        count_row = conn.execute("SELECT COUNT(*) AS cnt FROM projects").fetchone()
        if count_row and count_row["cnt"] == 0:
            _seed_demo_project(conn)


def _seed_demo_project(conn: sqlite3.Connection) -> None:
    now = datetime.now(timezone.utc).isoformat()
    project_id = str(uuid.uuid4())
    share_token = "demo-fintech-mvp"

    demo_analysis = {
        "confirmed_requirements": [
            {
                "title": "Customer & Admin Web Portal",
                "detail": "Needs a web dashboard for customers to track orders and an admin panel for staff.",
                "category": "Platform",
                "evidence": "we need a web portal where customers track orders and our team manages inventory",
            },
            {
                "title": "Stripe Online Payments",
                "detail": "Checkout must support card payments via Stripe.",
                "category": "Payments",
                "evidence": "checkout should use Stripe",
            },
        ],
        "unclear_items": [
            {
                "title": "Inventory Sync Source",
                "reason": "Unclear whether inventory is managed manually in-app or synced from Shopify/ERP.",
                "suggested_question": "Will inventory be managed directly inside this portal or synced with an existing tool?",
            },
            {
                "title": "Role Permissions",
                "reason": "Team roles and access levels for staff members are not specified.",
                "suggested_question": "Do all staff members have full admin access, or do you need separate roles?",
            },
        ],
        "missing_items": [
            {
                "title": "Shipping & Tax Calculation",
                "impact": "Affects checkout integration and third-party APIs.",
                "suggested_question": "How should shipping rates and taxes be calculated at checkout?",
            },
            {
                "title": "Email / SMS Notifications",
                "impact": "Order status updates require an email/SMS provider decision.",
                "suggested_question": "Should customers receive automated email or SMS updates on order status?",
            },
        ],
        "developer_suggestions": [
            {
                "title": "Use Stripe Checkout + Webhooks",
                "recommendation": "Using Stripe Hosted Checkout reduces PCI compliance scope and speeds up MVP delivery by ~1 week.",
                "priority": "high",
            },
            {
                "title": "Define Order Status State Machine",
                "recommendation": "Confirm exact order stages (Pending -> Paid -> Packed -> Shipped -> Delivered) before database schema lock.",
                "priority": "medium",
            },
        ],
        "brief_sections": {
            "overview": "Build a modern web portal for customer order tracking and internal inventory management with Stripe checkout.",
            "scope_included": [
                "Customer order tracking portal",
                "Internal staff inventory dashboard",
                "Stripe card payment integration",
            ],
            "out_of_scope": [
                "Native iOS/Android mobile apps (unless requested later)",
                "Custom ERP hardware barcode integration",
            ],
            "deliverables": [
                "Responsive Web Application",
                "Admin Inventory Panel",
                "Stripe Webhook Payment Flow",
            ],
            "risks_and_assumptions": [
                "Assuming single-currency (USD) unless client specifies multi-currency.",
                "Inventory sync and tax rules pending client clarification.",
            ],
        },
    }

    conn.execute(
        """
        INSERT INTO projects (
            id, name, project_type, client_name, client_email, client_company,
            deadline, budget, client_request, special_notes, share_token,
            link_status, clarity_score, ai_summary, analysis_json,
            created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            project_id,
            "NovaCart Order & Inventory Portal",
            "SaaS / Web App",
            "Sarah Jenkins",
            "sarah@novacart.io",
            "NovaCart Retail",
            "2026-01-25",
            "$6,500",
            "Hi! We need a web portal where customers track orders and our team manages inventory. Checkout should use Stripe. Needs to look clean and modern and launch next month.",
            "Client prefers fast MVP delivery. Suggest Stripe Hosted Checkout to keep timeline on track.",
            share_token,
            "shared",
            62,
            "Core portal and Stripe payment intent are clear, but inventory sync, staff roles, and shipping/tax rules need client confirmation before sprint kickoff.",
            json.dumps(demo_analysis),
            now,
            now,
        ),
    )

    demo_questions = [
        (
            str(uuid.uuid4()),
            project_id,
            "Will inventory be managed directly inside this portal or synced from an existing system?",
            "single_choice",
            json.dumps(["Managed directly in this portal", "Synced from Shopify / WooCommerce", "Imported via CSV"]),
            1,
            "",
            "",
            "Helps us design the database and sync workers early.",
            1,
            0,
            now,
        ),
        (
            str(uuid.uuid4()),
            project_id,
            "Do you need automated email or SMS notifications when an order status changes?",
            "multi_choice",
            json.dumps(["Email notifications", "SMS notifications", "In-app status page only"]),
            1,
            "",
            "",
            "Select all channels you want included in MVP.",
            1,
            1,
            now,
        ),
        (
            str(uuid.uuid4()),
            project_id,
            "Are you comfortable using Stripe Hosted Checkout to launch faster?",
            "yes_no",
            json.dumps([]),
            1,
            "",
            "",
            "Stripe Hosted Checkout saves ~1 week of custom PCI UI work.",
            1,
            2,
            now,
        ),
        (
            str(uuid.uuid4()),
            project_id,
            "Any specific shipping carriers or tax rules we should support at launch?",
            "text",
            json.dumps([]),
            0,
            "",
            "",
            "E.g., flat-rate shipping, FedEx/UPS live rates, US sales tax only.",
            1,
            3,
            now,
        ),
    ]

    conn.executemany(
        """
        INSERT INTO questions (
            id, project_id, question_text, question_type, options_json,
            is_required, image_url, image_caption, developer_note,
            ai_generated, order_index, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        demo_questions,
    )
