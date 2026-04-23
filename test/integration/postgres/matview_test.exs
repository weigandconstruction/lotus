defmodule Lotus.Integration.Postgres.MatviewTest do
  use Lotus.Case, async: false

  @moduletag :postgres

  alias Lotus.Schema
  alias Lotus.Test.Repo

  describe "list_tables/2 with materialized views (postgres)" do
    test "excludes matviews when include_views is false (default)" do
      {:ok, tables} = Schema.list_tables(Repo)

      refute {"public", "test_user_post_counts"} in tables
      refute {"reporting", "customer_order_totals"} in tables
    end

    test "includes matviews when include_views is true" do
      {:ok, tables} = Schema.list_tables(Repo, include_views: true)

      assert {"public", "test_user_post_counts"} in tables
      assert {"reporting", "customer_order_totals"} in tables
    end

    test "still includes base tables when include_views is true" do
      {:ok, tables} = Schema.list_tables(Repo, include_views: true)

      assert {"public", "test_users"} in tables
      assert {"public", "test_posts"} in tables
    end
  end

  describe "get_table_schema/3 with materialized views (postgres)" do
    test "returns columns for a matview in the default schema" do
      {:ok, schema} = Schema.get_table_schema(Repo, "test_user_post_counts")

      column_names = Enum.map(schema, & &1.name)
      assert "user_id" in column_names
      assert "user_name" in column_names
      assert "post_count" in column_names

      post_count_col = Enum.find(schema, &(&1.name == "post_count"))
      assert post_count_col.type =~ "bigint"
      assert post_count_col.primary_key == false
    end

    test "returns columns for a matview with explicit schema prefix" do
      {:ok, schema} =
        Schema.get_table_schema(Repo, "customer_order_totals", schema: "reporting")

      column_names = Enum.map(schema, & &1.name)
      assert "customer_id" in column_names
      assert "customer_name" in column_names
      assert "order_count" in column_names
      assert "total_spent" in column_names
    end
  end
end
