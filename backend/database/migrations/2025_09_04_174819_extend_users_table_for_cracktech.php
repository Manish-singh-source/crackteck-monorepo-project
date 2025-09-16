<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Role and authentication fields
            $table->foreignId('role_id')->nullable()->after('id')->constrained('roles');
            $table->string('phone', 15)->unique()->after('email');
            $table->string('otp_code', 6)->nullable()->after('password');
            $table->timestamp('otp_expiry')->nullable()->after('otp_code');

            // Personal information fields
            $table->text('address')->nullable()->after('phone');
            $table->string('aadhaar', 12)->nullable()->after('address');
            $table->string('pan', 10)->nullable()->after('aadhaar');

            // Document storage
            $table->json('documents')->nullable()->after('pan'); // Store multiple document paths

            // Account status
            $table->boolean('is_verified')->default(false)->after('documents');
            $table->boolean('is_active')->default(true)->after('is_verified');

            // Make email nullable since phone is primary identifier
            $table->string('email')->nullable()->change();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropForeign(['role_id']);
            $table->dropColumn([
                'role_id',
                'phone',
                'otp_code',
                'otp_expiry',
                'address',
                'aadhaar',
                'pan',
                'documents',
                'is_verified',
                'is_active'
            ]);

            // Revert email to not nullable
            $table->string('email')->nullable(false)->change();
        });
    }
};
