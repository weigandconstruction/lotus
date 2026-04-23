defmodule Lotus.Test.Repo.Migrations.CreateTestMatview do
  use Ecto.Migration

  def up do
    execute("""
    CREATE MATERIALIZED VIEW test_user_post_counts AS
    SELECT
      u.id AS user_id,
      u.name AS user_name,
      COUNT(p.id) AS post_count
    FROM test_users u
    LEFT JOIN test_posts p ON p.user_id = u.id
    GROUP BY u.id, u.name
    """)

    execute("""
    CREATE MATERIALIZED VIEW reporting.customer_order_totals AS
    SELECT
      c.id AS customer_id,
      c.name AS customer_name,
      COUNT(o.id) AS order_count,
      COALESCE(SUM(o.total_amount), 0) AS total_spent
    FROM reporting.customers c
    LEFT JOIN reporting.orders o ON o.customer_id = c.id
    GROUP BY c.id, c.name
    """)
  end

  def down do
    execute("DROP MATERIALIZED VIEW IF EXISTS reporting.customer_order_totals")
    execute("DROP MATERIALIZED VIEW IF EXISTS test_user_post_counts")
  end
end
