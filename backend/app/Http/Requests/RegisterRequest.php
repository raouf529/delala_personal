<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\Password;

class RegisterRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'user_name' => ['required', 'string', 'max:255'],
            'user_email' => ['required', 'string', 'email', 'max:255', 'unique:users,user_email'],
            'user_phone' => ['required', 'string', 'max:20', 'unique:users,user_phone'],
            'city_id' => ['required', 'integer', 'exists:locations,location_id'],
            'user_password' => ['required', 'string', 'confirmed', Password::min(8)],
        ];
    }

    /**
     * Get custom messages for validator errors.
     */
    public function messages(): array
    {
        return [
            'user_name.required' => 'Username is required',
            'user_email.required' => 'Email is required',
            'user_email.email' => 'Please enter a valid email address',
            'user_email.unique' => 'This email is already registered',
            'user_phone.required' => 'Phone number is required',
            'user_phone.unique' => 'This phone number is already registered',
            'city_id.required' => 'Location is required',
            'city_id.exists' => 'Selected location is invalid',
            'user_password.required' => 'Password is required',
            'user_password.confirmed' => 'Password confirmation does not match',
            'user_password.min' => 'Password must be at least 8 characters',
        ];
    }
}