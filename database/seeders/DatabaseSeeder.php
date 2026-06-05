<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Product;
use App\Models\Customer;
use App\Models\CustomerPrice;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Admin account
        User::create([
            'name'     => 'Owner',
            'username' => 'admin',
            'password' => bcrypt('admin123'),
            'role'     => 'admin',
        ]);

        // POS accounts
        User::create([
            'name'     => 'POS 1',
            'username' => 'pos1',
            'password' => bcrypt('pos123'),
            'role'     => 'pos',
        ]);

        User::create([
            'name'     => 'POS 2',
            'username' => 'pos2',
            'password' => bcrypt('pos123'),
            'role'     => 'pos',
        ]);

        // Products (no default price)
        $chicken = Product::create(['name' => 'Chicken', 'category' => 'chicken']);
        $pork    = Product::create(['name' => 'Pork Loin', 'category' => 'pork']);
        $beef    = Product::create(['name' => 'Beef', 'category' => 'beef']);

        // Sample customers
        $anna = Customer::create(['name' => 'Anna', 'balance' => 0]);
        $joy  = Customer::create(['name' => 'Joy', 'balance' => 0]);

        // Customer prices (per customer per product)
        CustomerPrice::insert([
            ['customer_id' => $anna->id, 'product_id' => $chicken->id, 'price_per_kg' => 169, 'created_at' => now(), 'updated_at' => now()],
            ['customer_id' => $anna->id, 'product_id' => $pork->id,    'price_per_kg' => 175, 'created_at' => now(), 'updated_at' => now()],
            ['customer_id' => $anna->id, 'product_id' => $beef->id,    'price_per_kg' => 320, 'created_at' => now(), 'updated_at' => now()],
            ['customer_id' => $joy->id,  'product_id' => $chicken->id, 'price_per_kg' => 165, 'created_at' => now(), 'updated_at' => now()],
            ['customer_id' => $joy->id,  'product_id' => $pork->id,    'price_per_kg' => 170, 'created_at' => now(), 'updated_at' => now()],
            ['customer_id' => $joy->id,  'product_id' => $beef->id,    'price_per_kg' => 315, 'created_at' => now(), 'updated_at' => now()],
        ]);
    }
}