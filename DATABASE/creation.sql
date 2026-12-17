
-- =========================================================
-- UNIVERSAL COLLECTION MANAGEMENT SYSTEM
-- Supabase PostgreSQL Database
-- =========================================================


-- =========================================================
-- 1. PROFILES
-- Supabase Auth remains responsible for authentication.
-- =========================================================

CREATE TABLE public.profiles (
    user_id UUID PRIMARY KEY
        REFERENCES auth.users(id) ON DELETE CASCADE,

    email TEXT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =========================================================
-- 2. COLLECTIONS
-- Each collection belongs to one user.
-- =========================================================

CREATE TABLE public.collections (
    collection_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES public.profiles(user_id) ON DELETE CASCADE,

    collection_name TEXT NOT NULL,
    collection_description TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (collection_id, user_id)
);


-- =========================================================
-- 3. ITEMS
-- Predefined fields for every item.
-- =========================================================

CREATE TABLE public.items (
    item_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    collection_id UUID NOT NULL
        REFERENCES public.collections(collection_id) ON DELETE CASCADE,

    item_image_url TEXT,
    item_name TEXT NOT NULL,
    item_description TEXT,
    item_price NUMERIC(10,2),
    item_date_obtained DATE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (item_id, collection_id)
);


-- =========================================================
-- 4. ATTRIBUTES
-- Custom attributes defined by each collection.
--
-- dropdown_id identifies the option group belonging
-- to a dropdown attribute.
-- =========================================================

CREATE TABLE public.attributes (
    attribute_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    collection_id UUID NOT NULL
        REFERENCES public.collections(collection_id) ON DELETE CASCADE,

    attribute_name TEXT NOT NULL,

    attribute_type TEXT NOT NULL CHECK (
        attribute_type IN ('TEXT', 'NUMBER', 'DATE', 'DROPDOWN')
    ),

    dropdown_id UUID,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (attribute_id, collection_id),

    UNIQUE (attribute_id, dropdown_id, collection_id)
);


-- =========================================================
-- 5. DROPDOWN OPTIONS
-- dropdown_id = identifies the dropdown group
-- option_id   = identifies an individual option
-- =========================================================

CREATE TABLE public.dropdown_options (
    dropdown_id UUID NOT NULL,
    collection_id UUID NOT NULL,
    attribute_id UUID NOT NULL,

    option_id UUID NOT NULL DEFAULT gen_random_uuid(),
    option_name TEXT NOT NULL,

    PRIMARY KEY (dropdown_id, option_id),

    UNIQUE (
        attribute_id,
        dropdown_id,
        option_id,
        collection_id
    ),

    FOREIGN KEY (attribute_id, dropdown_id, collection_id)
        REFERENCES public.attributes(
            attribute_id,
            dropdown_id,
            collection_id
        )
        ON DELETE CASCADE
);


-- =========================================================
-- 6. ATTRIBUTE VALUES
-- Stores custom values assigned to individual items.
--
-- Separate columns support different data types.
-- Old values can remain when an attribute type changes.
-- =========================================================

CREATE TABLE public.attribute_values (
    item_id UUID NOT NULL,
    attribute_id UUID NOT NULL,
    collection_id UUID NOT NULL,

    text_value TEXT,
    number_value NUMERIC,
    date_value DATE,

    dropdown_id UUID,
    option_id UUID,

    PRIMARY KEY (item_id, attribute_id),

    FOREIGN KEY (item_id, collection_id)
        REFERENCES public.items(item_id, collection_id)
        ON DELETE CASCADE,

    FOREIGN KEY (attribute_id, collection_id)
        REFERENCES public.attributes(attribute_id, collection_id)
        ON DELETE CASCADE,

    FOREIGN KEY (
        attribute_id,
        dropdown_id,
        option_id,
        collection_id
    )
        REFERENCES public.dropdown_options(
            attribute_id,
            dropdown_id,
            option_id,
            collection_id
        )
        ON DELETE RESTRICT,

    CHECK (
        (dropdown_id IS NULL AND option_id IS NULL)
        OR
        (dropdown_id IS NOT NULL AND option_id IS NOT NULL)
    )
);


-- =========================================================
-- 7. INDEXES
-- =========================================================

CREATE INDEX idx_collections_user_id
    ON public.collections(user_id);

CREATE INDEX idx_items_collection_id
    ON public.items(collection_id);

CREATE INDEX idx_attributes_collection_id
    ON public.attributes(collection_id);

CREATE INDEX idx_dropdown_options_attribute_id
    ON public.dropdown_options(attribute_id);

CREATE INDEX idx_attribute_values_attribute_id
    ON public.attribute_values(attribute_id);

CREATE INDEX idx_attribute_values_collection_id
    ON public.attribute_values(collection_id);


-- =========================================================
-- 8. AUTOMATIC PROFILE CREATION
-- Creates a profile when a Supabase Auth user registers.
-- Also synchronises the email when it changes.
-- =========================================================

CREATE OR REPLACE FUNCTION public.handle_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    INSERT INTO public.profiles (user_id, email)
    VALUES (NEW.id, NEW.email)
    ON CONFLICT (user_id)
    DO UPDATE SET email = EXCLUDED.email;

    RETURN NEW;
END;
$$;


CREATE TRIGGER on_auth_user_created
AFTER INSERT OR UPDATE OF email ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_auth_user();


-- =========================================================
-- 9. ENABLE ROW LEVEL SECURITY
-- =========================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attributes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dropdown_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attribute_values ENABLE ROW LEVEL SECURITY;


-- =========================================================
-- 10. RLS POLICIES
-- Users can only access data belonging to their account.
-- =========================================================


-- PROFILES

CREATE POLICY "Users manage their own profile"
ON public.profiles
FOR ALL
TO authenticated
USING (user_id = (SELECT auth.uid()))
WITH CHECK (user_id = (SELECT auth.uid()));


-- COLLECTIONS

CREATE POLICY "Users manage their own collections"
ON public.collections
FOR ALL
TO authenticated
USING (user_id = (SELECT auth.uid()))
WITH CHECK (user_id = (SELECT auth.uid()));


-- ITEMS

CREATE POLICY "Users manage their own items"
ON public.items
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = items.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = items.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
);


-- ATTRIBUTES

CREATE POLICY "Users manage their own attributes"
ON public.attributes
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = attributes.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = attributes.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
);


-- DROPDOWN OPTIONS

CREATE POLICY "Users manage their own dropdown options"
ON public.dropdown_options
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = dropdown_options.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = dropdown_options.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
);


-- ATTRIBUTE VALUES

CREATE POLICY "Users manage their own attribute values"
ON public.attribute_values
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = attribute_values.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.collections c
        WHERE c.collection_id = attribute_values.collection_id
          AND c.user_id = (SELECT auth.uid())
    )
);
