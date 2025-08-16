-- Location: supabase/migrations/20250815191741_la_cav_wine_complete_schema.sql
-- Schema Analysis: Fresh project - no existing schema
-- Integration Type: Complete wine app implementation
-- Dependencies: None (fresh schema)

-- 1. TYPES FIRST
CREATE TYPE public.wine_type AS ENUM ('tinto', 'blanco', 'rosado', 'espumante', 'dulce');
CREATE TYPE public.wine_category AS ENUM ('reserva', 'gran_reserva', 'premium', 'ultra_premium', 'icono');
CREATE TYPE public.user_role AS ENUM ('user', 'admin', 'sommelier');
CREATE TYPE public.cellar_visibility AS ENUM ('private', 'friends', 'public');
CREATE TYPE public.order_status AS ENUM ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled');
CREATE TYPE public.rating_context AS ENUM ('tasting', 'purchase', 'cellar_note');

-- 2. CORE USER TABLES
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    role public.user_role DEFAULT 'user'::public.user_role,
    avatar_url TEXT,
    location TEXT,
    bio TEXT,
    wine_preferences JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. WINE SYSTEM TABLES
CREATE TABLE public.wineries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    region TEXT NOT NULL,
    country TEXT DEFAULT 'Chile',
    description TEXT,
    established_year INTEGER,
    website_url TEXT,
    image_url TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE public.wines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    winery_id UUID NOT NULL REFERENCES public.wineries(id) ON DELETE CASCADE,
    wine_type public.wine_type NOT NULL,
    category public.wine_category DEFAULT 'reserva'::public.wine_category,
    vintage_year INTEGER NOT NULL,
    alcohol_content DECIMAL(4,2),
    description TEXT,
    tasting_notes TEXT,
    food_pairings TEXT[],
    serving_temperature_min INTEGER,
    serving_temperature_max INTEGER,
    price DECIMAL(10,2),
    image_url TEXT,
    average_rating DECIMAL(3,2) DEFAULT 0,
    total_ratings INTEGER DEFAULT 0,
    stock_quantity INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 4. USER ENGAGEMENT TABLES
CREATE TABLE public.wine_ratings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    wine_id UUID NOT NULL REFERENCES public.wines(id) ON DELETE CASCADE,
    rating DECIMAL(2,1) NOT NULL CHECK (rating >= 0 AND rating <= 5),
    review_text TEXT,
    context public.rating_context DEFAULT 'tasting'::public.rating_context,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, wine_id, context)
);

CREATE TABLE public.wine_favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    wine_id UUID NOT NULL REFERENCES public.wines(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, wine_id)
);

CREATE TABLE public.virtual_cellars (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    name TEXT NOT NULL DEFAULT 'Mi Cava',
    description TEXT,
    visibility public.cellar_visibility DEFAULT 'private'::public.cellar_visibility,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE public.cellar_wines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cellar_id UUID NOT NULL REFERENCES public.virtual_cellars(id) ON DELETE CASCADE,
    wine_id UUID NOT NULL REFERENCES public.wines(id) ON DELETE CASCADE,
    quantity INTEGER DEFAULT 1,
    purchase_price DECIMAL(10,2),
    purchase_date DATE,
    drink_from DATE,
    drink_until DATE,
    storage_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(cellar_id, wine_id)
);

-- 5. SHOPPING TABLES
CREATE TABLE public.shopping_carts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id)
);

CREATE TABLE public.cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cart_id UUID NOT NULL REFERENCES public.shopping_carts(id) ON DELETE CASCADE,
    wine_id UUID NOT NULL REFERENCES public.wines(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL DEFAULT 1,
    price_per_item DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(cart_id, wine_id)
);

CREATE TABLE public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    order_number TEXT NOT NULL UNIQUE,
    status public.order_status DEFAULT 'pending'::public.order_status,
    total_amount DECIMAL(10,2) NOT NULL,
    shipping_address JSONB NOT NULL,
    billing_address JSONB,
    payment_method TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    wine_id UUID NOT NULL REFERENCES public.wines(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL,
    price_per_item DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. SEARCH AND RECOMMENDATIONS
CREATE TABLE public.wine_search_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    search_query TEXT NOT NULL,
    search_filters JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 7. INDEXES FOR PERFORMANCE
CREATE INDEX idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX idx_wines_winery_id ON public.wines(winery_id);
CREATE INDEX idx_wines_type ON public.wines(wine_type);
CREATE INDEX idx_wines_average_rating ON public.wines(average_rating DESC);
CREATE INDEX idx_wines_price ON public.wines(price);
CREATE INDEX idx_wine_ratings_user_id ON public.wine_ratings(user_id);
CREATE INDEX idx_wine_ratings_wine_id ON public.wine_ratings(wine_id);
CREATE INDEX idx_wine_favorites_user_id ON public.wine_favorites(user_id);
CREATE INDEX idx_cellar_wines_cellar_id ON public.cellar_wines(cellar_id);
CREATE INDEX idx_cart_items_cart_id ON public.cart_items(cart_id);
CREATE INDEX idx_order_items_order_id ON public.order_items(order_id);
CREATE INDEX idx_wine_search_user_id ON public.wine_search_history(user_id);
CREATE INDEX idx_virtual_cellars_user_id ON public.virtual_cellars(user_id);
CREATE INDEX idx_orders_user_id ON public.orders(user_id);
CREATE INDEX idx_orders_status ON public.orders(status);

-- 8. ENABLE ROW LEVEL SECURITY
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wineries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wine_ratings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wine_favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.virtual_cellars ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cellar_wines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shopping_carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wine_search_history ENABLE ROW LEVEL SECURITY;

-- 9. RLS POLICIES

-- User Profiles (Pattern 1: Core User Tables)
CREATE POLICY "users_manage_own_user_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- Wineries (Pattern 4: Public Read, Admin Write)
CREATE POLICY "public_can_read_wineries"
ON public.wineries
FOR SELECT
TO public
USING (true);

CREATE POLICY "admins_manage_wineries"
ON public.wineries
FOR ALL
TO authenticated
USING (EXISTS (
    SELECT 1 FROM auth.users au
    WHERE au.id = auth.uid() 
    AND (au.raw_user_meta_data->>'role' = 'admin')
))
WITH CHECK (EXISTS (
    SELECT 1 FROM auth.users au
    WHERE au.id = auth.uid() 
    AND (au.raw_user_meta_data->>'role' = 'admin')
));

-- Wines (Pattern 4: Public Read, Admin Write)
CREATE POLICY "public_can_read_wines"
ON public.wines
FOR SELECT
TO public
USING (true);

CREATE POLICY "admins_manage_wines"
ON public.wines
FOR ALL
TO authenticated
USING (EXISTS (
    SELECT 1 FROM auth.users au
    WHERE au.id = auth.uid() 
    AND (au.raw_user_meta_data->>'role' = 'admin')
))
WITH CHECK (EXISTS (
    SELECT 1 FROM auth.users au
    WHERE au.id = auth.uid() 
    AND (au.raw_user_meta_data->>'role' = 'admin')
));

-- Wine Ratings (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_wine_ratings"
ON public.wine_ratings
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Wine Favorites (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_wine_favorites"
ON public.wine_favorites
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Virtual Cellars (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_virtual_cellars"
ON public.virtual_cellars
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Cellar Wines (Pattern 5: User Validation for Related Tables)
CREATE OR REPLACE FUNCTION public.owns_cellar(cellar_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.virtual_cellars vc
    WHERE vc.id = cellar_uuid AND vc.user_id = auth.uid()
)
$$;

CREATE POLICY "users_manage_own_cellar_wines"
ON public.cellar_wines
FOR ALL
TO authenticated
USING (public.owns_cellar(cellar_id))
WITH CHECK (public.owns_cellar(cellar_id));

-- Shopping Carts (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_shopping_carts"
ON public.shopping_carts
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Cart Items (Pattern 5: User Validation for Related Tables)
CREATE OR REPLACE FUNCTION public.owns_cart(cart_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.shopping_carts sc
    WHERE sc.id = cart_uuid AND sc.user_id = auth.uid()
)
$$;

CREATE POLICY "users_manage_own_cart_items"
ON public.cart_items
FOR ALL
TO authenticated
USING (public.owns_cart(cart_id))
WITH CHECK (public.owns_cart(cart_id));

-- Orders (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_orders"
ON public.orders
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Order Items (Pattern 5: User Validation for Related Tables)
CREATE OR REPLACE FUNCTION public.owns_order(order_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.orders o
    WHERE o.id = order_uuid AND o.user_id = auth.uid()
)
$$;

CREATE POLICY "users_manage_own_order_items"
ON public.order_items
FOR ALL
TO authenticated
USING (public.owns_order(order_id))
WITH CHECK (public.owns_order(order_id));

-- Wine Search History (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_wine_search_history"
ON public.wine_search_history
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- 10. UTILITY FUNCTIONS
CREATE OR REPLACE FUNCTION public.update_wine_rating_stats()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        UPDATE public.wines
        SET 
            average_rating = COALESCE((
                SELECT ROUND(AVG(rating), 2)
                FROM public.wine_ratings
                WHERE wine_id = OLD.wine_id
            ), 0),
            total_ratings = (
                SELECT COUNT(*)
                FROM public.wine_ratings
                WHERE wine_id = OLD.wine_id
            )
        WHERE id = OLD.wine_id;
        RETURN OLD;
    ELSE
        UPDATE public.wines
        SET 
            average_rating = COALESCE((
                SELECT ROUND(AVG(rating), 2)
                FROM public.wine_ratings
                WHERE wine_id = NEW.wine_id
            ), 0),
            total_ratings = (
                SELECT COUNT(*)
                FROM public.wine_ratings
                WHERE wine_id = NEW.wine_id
            )
        WHERE id = NEW.wine_id;
        RETURN NEW;
    END IF;
END;
$$;

CREATE TRIGGER trigger_update_wine_rating_stats
    AFTER INSERT OR UPDATE OR DELETE ON public.wine_ratings
    FOR EACH ROW EXECUTE FUNCTION public.update_wine_rating_stats();

-- 11. AUTO USER PROFILE CREATION
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_profiles (id, email, full_name, role)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        COALESCE(NEW.raw_user_meta_data->>'role', 'user')::public.user_role
    );
    
    -- Create default virtual cellar
    INSERT INTO public.virtual_cellars (user_id, name, description)
    VALUES (NEW.id, 'Mi Cava Personal', 'Mi colección personal de vinos');
    
    -- Create shopping cart
    INSERT INTO public.shopping_carts (user_id)
    VALUES (NEW.id);
    
    RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 12. STORAGE BUCKETS
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES 
    ('wine-images', 'wine-images', true, 10485760, ARRAY['image/jpeg', 'image/png', 'image/webp']),
    ('user-avatars', 'user-avatars', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']);

-- Storage RLS Policies
CREATE POLICY "public_can_view_wine_images"
ON storage.objects
FOR SELECT
TO public
USING (bucket_id = 'wine-images');

CREATE POLICY "admins_manage_wine_images"
ON storage.objects
FOR ALL
TO authenticated
USING (
    bucket_id = 'wine-images'
    AND EXISTS (
        SELECT 1 FROM auth.users au
        WHERE au.id = auth.uid() 
        AND (au.raw_user_meta_data->>'role' = 'admin')
    )
)
WITH CHECK (
    bucket_id = 'wine-images'
    AND EXISTS (
        SELECT 1 FROM auth.users au
        WHERE au.id = auth.uid() 
        AND (au.raw_user_meta_data->>'role' = 'admin')
    )
);

CREATE POLICY "users_manage_own_avatars"
ON storage.objects
FOR ALL
TO authenticated
USING (
    bucket_id = 'user-avatars'
    AND owner = auth.uid()
    AND (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'user-avatars'
    AND owner = auth.uid()
    AND (storage.foldername(name))[1] = auth.uid()::text
);

-- 13. MOCK DATA
DO $$
DECLARE
    admin_uuid UUID := gen_random_uuid();
    user_uuid UUID := gen_random_uuid();
    winery1_uuid UUID := gen_random_uuid();
    winery2_uuid UUID := gen_random_uuid();
    winery3_uuid UUID := gen_random_uuid();
    wine1_uuid UUID := gen_random_uuid();
    wine2_uuid UUID := gen_random_uuid();
    wine3_uuid UUID := gen_random_uuid();
    wine4_uuid UUID := gen_random_uuid();
    wine5_uuid UUID := gen_random_uuid();
BEGIN
    -- Create auth users
    INSERT INTO auth.users (
        id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
        created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
        is_sso_user, is_anonymous, confirmation_token, confirmation_sent_at,
        recovery_token, recovery_sent_at, email_change_token_new, email_change,
        email_change_sent_at, email_change_token_current, email_change_confirm_status,
        reauthentication_token, reauthentication_sent_at, phone, phone_change,
        phone_change_token, phone_change_sent_at
    ) VALUES
        (admin_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'admin@lacav.cl', crypt('Admin123!', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Admin La CAV", "role": "admin"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        (user_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'user@lacav.cl', crypt('User123!', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Usuario Demo", "role": "user"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null);

    -- Create wineries
    INSERT INTO public.wineries (id, name, region, country, description, established_year, website_url, image_url) VALUES
        (winery1_uuid, 'Viña Santa Rita', 'Valle del Maipo', 'Chile', 'Una de las viñas más prestigiosas de Chile, conocida por sus vinos de alta calidad y tradición familiar.', 1880, 'https://santarita.com', 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&h=600&fit=crop'),
        (winery2_uuid, 'Concha y Toro', 'Valle de Casablanca', 'Chile', 'La viña más grande de Chile y una de las más reconocidas mundialmente.', 1883, 'https://conchaytoro.com', 'https://images.unsplash.com/photo-1516594798947-e65505dbb29d?w=800&h=600&fit=crop'),
        (winery3_uuid, 'Viña Errázuriz', 'Valle de Aconcagua', 'Chile', 'Pioneros en la producción de vinos premium en Chile.', 1870, 'https://errazuriz.com', 'https://images.unsplash.com/photo-1474722883778-792e7990302f?w=800&h=600&fit=crop');

    -- Create wines
    INSERT INTO public.wines (id, name, winery_id, wine_type, category, vintage_year, alcohol_content, description, tasting_notes, food_pairings, serving_temperature_min, serving_temperature_max, price, image_url) VALUES
        (wine1_uuid, 'Carmenère Reserva Gran Terroir', winery1_uuid, 'tinto', 'reserva', 2021, 14.5, 'Un Carmenère expresivo que refleja el terroir único del Valle del Maipo.', 'Notas de frutas rojas maduras, especias dulces y toques herbales característicos del Carmenère.', ARRAY['Carnes rojas', 'Quesos maduros', 'Platos especiados'], 16, 18, 12990.00, 'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?w=800&h=600&fit=crop'),
        (wine2_uuid, 'Sauvignon Blanc Reserva', winery2_uuid, 'blanco', 'reserva', 2022, 12.5, 'Un Sauvignon Blanc fresco y vibrante del Valle de Casablanca.', 'Aromas intensos de frutas cítricas y tropicales, con notas herbales y mineral.', ARRAY['Mariscos', 'Pescados', 'Ensaladas'], 8, 10, 8990.00, 'https://images.unsplash.com/photo-1547595628-c61a29f496f0?w=800&h=600&fit=crop'),
        (wine3_uuid, 'Cabernet Sauvignon Gran Reserva', winery1_uuid, 'tinto', 'gran_reserva', 2020, 14.8, 'Un Cabernet Sauvignon de carácter, con gran estructura y potencial de guarda.', 'Intenso color rojo rubí, con aromas de cassis, cedro y vainilla. Taninos firmes y elegantes.', ARRAY['Cordero', 'Carnes a la parrilla', 'Quesos curados'], 16, 18, 18990.00, 'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?w=800&h=600&fit=crop'),
        (wine4_uuid, 'Pinot Noir Reserva', winery3_uuid, 'tinto', 'reserva', 2021, 13.5, 'Un Pinot Noir elegante y complejo del fresco Valle de Aconcagua.', 'Delicados aromas de cerezas y frambuesas, con sutiles notas especiadas y florales.', ARRAY['Salmón', 'Pato', 'Hongos'], 14, 16, 14990.00, 'https://images.unsplash.com/photo-1474722883778-792e7990302f?w=800&h=600&fit=crop'),
        (wine5_uuid, 'Chardonnay Reserva', winery2_uuid, 'blanco', 'reserva', 2022, 13.2, 'Un Chardonnay equilibrado con paso por barrica y gran expresión frutal.', 'Aromas de manzana verde, pera y notas de vainilla. En boca es cremoso y bien estructurado.', ARRAY['Pollo', 'Pescados con salsa', 'Pasta'], 10, 12, 11990.00, 'https://images.unsplash.com/photo-1558346490-a72e53ae2d4f?w=800&h=600&fit=crop');

    -- Create some ratings for the wines
    INSERT INTO public.wine_ratings (user_id, wine_id, rating, review_text, context) VALUES
        (user_uuid, wine1_uuid, 4.5, 'Excelente Carmenère, muy bien balanceado', 'tasting'),
        (admin_uuid, wine1_uuid, 4.2, 'Buen representante de la cepa', 'tasting'),
        (user_uuid, wine2_uuid, 4.0, 'Fresco y fácil de beber', 'purchase'),
        (admin_uuid, wine3_uuid, 4.7, 'Gran estructura, perfecto para guarda', 'tasting'),
        (user_uuid, wine4_uuid, 4.3, 'Muy elegante, gran fineza', 'cellar_note');

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key error: %', SQLERRM;
    WHEN unique_violation THEN
        RAISE NOTICE 'Unique constraint error: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Unexpected error: %', SQLERRM;
END $$;