// Quick test to verify Supabase connection
require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey = process.env.SUPABASE_KEY;

console.log('URL:', supabaseUrl);
console.log('Key:', supabaseKey?.substring(0, 20) + '...');

const supabase = createClient(supabaseUrl, supabaseKey);

async function test() {
    console.log('\n--- Test 1: Read from users table ---');
    const { data: readData, error: readError } = await supabase
        .from('users')
        .select('*');

    if (readError) {
        console.log('❌ Read Error:', readError.message);
        console.log('   Details:', JSON.stringify(readError, null, 2));
    } else {
        console.log('✅ Read OK. Rows:', readData.length);
    }

    console.log('\n--- Test 2: Insert test user ---');
    const { data: insertData, error: insertError } = await supabase
        .from('users')
        .insert({
            username: 'test_koneksi',
            password_hash: 'test_hash_123',
            saldo_uang: 10000,
        })
        .select()
        .single();

    if (insertError) {
        console.log('❌ Insert Error:', insertError.message);
        console.log('   Code:', insertError.code);
        console.log('   Details:', JSON.stringify(insertError, null, 2));
    } else {
        console.log('✅ Insert OK:', JSON.stringify(insertData, null, 2));

        // Clean up test data
        await supabase.from('users').delete().eq('username', 'test_koneksi');
        console.log('🧹 Test data cleaned up');
    }
}

test().catch(err => console.error('Fatal error:', err));
