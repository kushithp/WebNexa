// Re-export all types
export * from './types';

// Database types for Supabase client
import { Organization, User, OrganizationMember, MenuCategory, MenuItem } from './types';

export type Database = {
  public: {
    Tables: {
      organizations: {
        Row: Organization;
        Insert: Omit<Organization, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<Organization, 'id' | 'updated_at'>>;
      };
      users: {
        Row: User;
        Insert: Omit<User, 'id' | 'created_at'>;
        Update: Partial<Omit<User, 'id' | 'created_at'>>;
      };
      organization_members: {
        Row: OrganizationMember;
        Insert: Omit<OrganizationMember, 'id' | 'created_at'>;
        Update: Partial<Omit<OrganizationMember, 'id' | 'created_at'>>;
      };
      menu_categories: {
        Row: MenuCategory;
        Insert: Omit<MenuCategory, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<MenuCategory, 'id' | 'updated_at'>>;
      };
      menu_items: {
        Row: MenuItem;
        Insert: Omit<MenuItem, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<MenuItem, 'id' | 'updated_at'>>;
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: {
      subscription_plan: 'starter' | 'growth' | 'business' | 'enterprise';
      subscription_status: 'active' | 'inactive' | 'suspended';
      user_role: 'owner' | 'admin' | 'manager';
    };
  };
};