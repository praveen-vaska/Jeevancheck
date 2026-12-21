"""Initial JeevanCheck PostgreSQL schema"""

from alembic import op
import sqlalchemy as sa

revision = "0001_initial"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "users",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("email", sa.String(255), nullable=False, server_default=""),
        sa.Column("name", sa.String(255), nullable=False, server_default="JeevanCheck User"),
        sa.Column("phone", sa.String(40), nullable=False, server_default=""),
        sa.Column("country", sa.String(80), nullable=False, server_default="India"),
        sa.Column("preferred_language", sa.String(40), nullable=False, server_default="English"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "health_profiles",
        sa.Column("user_id", sa.String(128), sa.ForeignKey("users.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("age_group", sa.String(40), nullable=False, server_default="adult"),
        sa.Column("gender", sa.String(40), nullable=False, server_default=""),
        sa.Column("country", sa.String(80), nullable=False, server_default="India"),
        sa.Column("preferred_language", sa.String(40), nullable=False, server_default="English"),
        sa.Column("dietary_preference", sa.String(60), nullable=False, server_default="vegetarian"),
        sa.Column("has_diabetes", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("has_high_blood_pressure", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("has_heart_concerns", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("has_high_cholesterol", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("is_pregnant_or_nursing", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("has_sensitive_skin", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("allergies", sa.JSON(), nullable=False),
        sa.Column("other_conditions", sa.JSON(), nullable=False),
        sa.Column("privacy_consent_accepted", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "products",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("name", sa.String(255), nullable=False),
        sa.Column("brand", sa.String(255), nullable=False, server_default=""),
        sa.Column("category", sa.String(60), nullable=False, server_default="food"),
        sa.Column("barcode", sa.String(64), nullable=False, server_default=""),
        sa.Column("summary", sa.Text(), nullable=False, server_default=""),
        sa.Column("ingredients", sa.JSON(), nullable=False),
        sa.Column("nutrition", sa.JSON(), nullable=False),
        sa.Column("allergens", sa.JSON(), nullable=False),
        sa.Column("data_source", sa.String(128), nullable=False, server_default="JeevanCheck Database"),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "ingredients",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("name", sa.String(255), nullable=False),
        sa.Column("aliases", sa.JSON(), nullable=False),
        sa.Column("purpose", sa.String(255), nullable=False, server_default=""),
        sa.Column("categories", sa.JSON(), nullable=False),
        sa.Column("simple_explanation", sa.Text(), nullable=False, server_default=""),
        sa.Column("evidence", sa.Text(), nullable=False, server_default=""),
        sa.Column("allergen_relevance", sa.JSON(), nullable=False),
        sa.Column("considerations", sa.JSON(), nullable=False),
        sa.Column("sources", sa.JSON(), nullable=False),
    )
    op.create_table(
        "scans",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("user_id", sa.String(128), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("product_id", sa.String(128), nullable=False, server_default=""),
        sa.Column("product_name", sa.String(255), nullable=False),
        sa.Column("manufacturer", sa.String(255), nullable=False, server_default=""),
        sa.Column("category", sa.String(60), nullable=False, server_default="food"),
        sa.Column("scan_method", sa.String(60), nullable=False, server_default="ocr"),
        sa.Column("ocr_confidence", sa.Float(), nullable=False, server_default="0.85"),
        sa.Column("verdict_level", sa.String(40), nullable=False, server_default="caution"),
        sa.Column("raw_label_text", sa.Text(), nullable=False, server_default=""),
        sa.Column("structured_payload", sa.JSON(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "analyses",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("user_id", sa.String(128), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("product_id", sa.String(128), nullable=False, server_default=""),
        sa.Column("product_name", sa.String(255), nullable=False),
        sa.Column("verdict", sa.String(60), nullable=False),
        sa.Column("payload", sa.JSON(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "saved_products",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("user_id", sa.String(128), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("product_id", sa.String(128), nullable=False),
        sa.Column("product_name", sa.String(255), nullable=False),
        sa.Column("category", sa.String(60), nullable=False, server_default="food"),
        sa.Column("last_analyzed_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "complaints",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("user_id", sa.String(128), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("category", sa.String(120), nullable=False),
        sa.Column("product_name", sa.String(255), nullable=False),
        sa.Column("manufacturer", sa.String(255), nullable=False, server_default=""),
        sa.Column("purchase_date", sa.String(60), nullable=False, server_default=""),
        sa.Column("description", sa.Text(), nullable=False),
        sa.Column("generated_draft", sa.Text(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "notifications",
        sa.Column("id", sa.String(128), primary_key=True),
        sa.Column("user_id", sa.String(128), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("title", sa.String(255), nullable=False),
        sa.Column("message", sa.Text(), nullable=False),
        sa.Column("notice_type", sa.String(60), nullable=False, server_default="awareness"),
        sa.Column("is_read", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )


def downgrade() -> None:
    op.drop_table("notifications")
    op.drop_table("complaints")
    op.drop_table("saved_products")
    op.drop_table("analyses")
    op.drop_table("scans")
    op.drop_table("ingredients")
    op.drop_table("products")
    op.drop_table("health_profiles")
    op.drop_table("users")
