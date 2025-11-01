CREATE TYPE "public"."appointment_status" AS ENUM('Scheduled', 'In Progress', 'Completed', 'Cancelled', 'No Show');--> statement-breakpoint
CREATE TYPE "public"."asset_category" AS ENUM('HVAC', 'Boiler', 'Water Heater', 'Fridge', 'Range/Oven', 'Microwave', 'Dishwasher', 'Washer', 'Dryer', 'Disposal', 'Smoke/CO', 'Roof', 'Windows', 'Irrigation', 'Sump Pump', 'Panel', 'Garage Door', 'Security');--> statement-breakpoint
CREATE TYPE "public"."asset_type" AS ENUM('building', 'improvement', 'equipment', 'furniture');--> statement-breakpoint
CREATE TYPE "public"."case_priority" AS ENUM('Low', 'Medium', 'High', 'Urgent');--> statement-breakpoint
CREATE TYPE "public"."case_status" AS ENUM('New', 'In Review', 'Scheduled', 'In Progress', 'On Hold', 'Resolved', 'Closed');--> statement-breakpoint
CREATE TYPE "public"."channel_type" AS ENUM('sms', 'email', 'voice', 'web');--> statement-breakpoint
CREATE TYPE "public"."depreciation_method" AS ENUM('straight_line', 'accelerated');--> statement-breakpoint
CREATE TYPE "public"."lease_status" AS ENUM('Active', 'Expired', 'Terminated', 'Pending');--> statement-breakpoint
CREATE TYPE "public"."maintenance_reminder_status" AS ENUM('Pending', 'Completed', 'Overdue');--> statement-breakpoint
CREATE TYPE "public"."message_direction" AS ENUM('inbound', 'outbound');--> statement-breakpoint
CREATE TYPE "public"."message_status" AS ENUM('received', 'processing', 'processed', 'replied', 'failed', 'archived');--> statement-breakpoint
CREATE TYPE "public"."ownership_entity_type" AS ENUM('LLC', 'Individual');--> statement-breakpoint
CREATE TYPE "public"."payment_status" AS ENUM('Paid', 'Unpaid', 'Skipped', 'Partial');--> statement-breakpoint
CREATE TYPE "public"."property_type" AS ENUM('Single Family', 'Condo', 'Townhome', 'Residential Building', 'Commercial Unit', 'Commercial Building');--> statement-breakpoint
CREATE TYPE "public"."proposed_slot_status" AS ENUM('Pending', 'Selected', 'Declined');--> statement-breakpoint
CREATE TYPE "public"."reminder_channel" AS ENUM('inapp', 'email', 'sms', 'push');--> statement-breakpoint
CREATE TYPE "public"."reminder_scope" AS ENUM('entity', 'property', 'lease', 'asset');--> statement-breakpoint
CREATE TYPE "public"."reminder_status" AS ENUM('Pending', 'Overdue', 'Completed', 'Cancelled');--> statement-breakpoint
CREATE TYPE "public"."reminder_type" AS ENUM('rent', 'lease', 'regulatory', 'maintenance', 'custom');--> statement-breakpoint
CREATE TYPE "public"."reschedule_request_status" AS ENUM('Pending', 'Accepted', 'Declined', 'Cancelled');--> statement-breakpoint
CREATE TYPE "public"."schedule_e_category" AS ENUM('advertising', 'auto_travel', 'cleaning_maintenance', 'commissions', 'insurance', 'legal_professional', 'management_fees', 'mortgage_interest', 'other_interest', 'repairs', 'supplies', 'taxes', 'utilities', 'depreciation', 'other_expenses', 'capital_improvements');--> statement-breakpoint
CREATE TYPE "public"."scheduling_mode" AS ENUM('contractor_first', 'mutual_availability');--> statement-breakpoint
CREATE TYPE "public"."thread_scope" AS ENUM('unit', 'case', 'entity');--> statement-breakpoint
CREATE TYPE "public"."transaction_type" AS ENUM('Income', 'Expense');--> statement-breakpoint
CREATE TYPE "public"."vendor_type" AS ENUM('individual', 'corporation', 'partnership', 'llc');--> statement-breakpoint
CREATE TABLE "appointment_proposals" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" varchar NOT NULL,
	"contractor_id" varchar NOT NULL,
	"status" varchar DEFAULT 'pending' NOT NULL,
	"estimated_cost" numeric(10, 2),
	"estimated_duration_minutes" integer,
	"notes" text,
	"selected_slot_id" varchar,
	"auto_approved" boolean DEFAULT false,
	"auto_approval_reason" text,
	"admin_approved_by" varchar,
	"admin_approved_at" timestamp,
	"admin_denial_reason" text,
	"expires_at" timestamp,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "appointments" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" varchar NOT NULL,
	"contractor_id" varchar NOT NULL,
	"org_id" varchar NOT NULL,
	"title" text,
	"scheduled_start_at" timestamp with time zone NOT NULL,
	"scheduled_end_at" timestamp with time zone NOT NULL,
	"actual_start_at" timestamp with time zone,
	"actual_end_at" timestamp with time zone,
	"status" "appointment_status" DEFAULT 'Scheduled',
	"priority" varchar DEFAULT 'Medium',
	"notes" text,
	"requires_tenant_access" boolean DEFAULT false,
	"tenant_approved" boolean DEFAULT false,
	"tenant_approved_at" timestamp with time zone,
	"approval_token" varchar,
	"approval_expires_at" timestamp,
	"proposed_by" varchar,
	"google_calendar_event_id" varchar,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "approval_policies" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"name" varchar NOT NULL,
	"is_active" boolean DEFAULT true NOT NULL,
	"trusted_contractor_ids" text[] DEFAULT '{}',
	"auto_approve_weekdays" boolean DEFAULT true,
	"auto_approve_weekends" boolean DEFAULT false,
	"auto_approve_evenings" boolean DEFAULT false,
	"block_vacation_dates" boolean DEFAULT false,
	"vacation_start_date" timestamp,
	"vacation_end_date" timestamp,
	"auto_approve_cost_limit" numeric(10, 2),
	"require_approval_over" numeric(10, 2),
	"auto_approve_emergencies" boolean DEFAULT true,
	"involvement_mode" varchar DEFAULT 'balanced' NOT NULL,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "asset_extracts" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"asset_id" varchar NOT NULL,
	"source_photo_url" varchar NOT NULL,
	"extract_json" jsonb,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "assets" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"unit_id" varchar,
	"property_id" varchar,
	"category" "asset_category" NOT NULL,
	"make" varchar,
	"model" varchar,
	"serial" varchar,
	"mfg_year" integer,
	"install_date" timestamp,
	"warranty_end" timestamp,
	"last_service_at" timestamp,
	"next_service_at" timestamp,
	"photos" text[],
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "cam_categories" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"name" varchar NOT NULL,
	"code" varchar,
	"description" text,
	"is_active" boolean DEFAULT true,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "cam_entries" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"property_id" varchar NOT NULL,
	"category_id" varchar NOT NULL,
	"transaction_id" varchar,
	"amount" numeric(10, 2) NOT NULL,
	"ytd_estimate" numeric(10, 2),
	"month" integer NOT NULL,
	"year" integer NOT NULL,
	"notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "case_events" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" varchar NOT NULL,
	"type" varchar NOT NULL,
	"description" text NOT NULL,
	"metadata" jsonb,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "case_media" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" varchar NOT NULL,
	"url" varchar NOT NULL,
	"type" varchar NOT NULL,
	"caption" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "channel_messages" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"channel_type" "channel_type" NOT NULL,
	"direction" "message_direction" NOT NULL,
	"status" "message_status" DEFAULT 'received',
	"from_phone" varchar,
	"from_email" varchar,
	"to_phone" varchar,
	"to_email" varchar,
	"tenant_id" varchar,
	"contractor_id" varchar,
	"unit_id" varchar,
	"property_id" varchar,
	"subject" text,
	"body" text NOT NULL,
	"raw_data" jsonb,
	"ai_sentiment" varchar,
	"ai_urgency_score" integer,
	"ai_category" varchar,
	"ai_summary" text,
	"ai_extracted_issue" text,
	"case_id" varchar,
	"conversation_thread_id" varchar,
	"maya_response_sent" boolean DEFAULT false,
	"maya_response_body" text,
	"maya_response_sent_at" timestamp,
	"call_duration" integer,
	"recording_url" varchar,
	"transcription_url" varchar,
	"external_id" varchar,
	"attachments" text[] DEFAULT '{}',
	"created_at" timestamp DEFAULT now(),
	"processed_at" timestamp
);
--> statement-breakpoint
CREATE TABLE "channel_settings" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"twilio_phone_number" varchar,
	"twilio_account_sid" varchar,
	"sms_enabled" boolean DEFAULT false,
	"voice_enabled" boolean DEFAULT false,
	"inbound_email_address" varchar,
	"sendgrid_domain" varchar,
	"email_enabled" boolean DEFAULT false,
	"auto_response_enabled" boolean DEFAULT true,
	"business_hours_only" boolean DEFAULT false,
	"business_hours_start" varchar DEFAULT '09:00',
	"business_hours_end" varchar DEFAULT '17:00',
	"require_identity_verification" boolean DEFAULT true,
	"auto_create_cases" boolean DEFAULT true,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "chat_messages" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"thread_id" varchar NOT NULL,
	"sender_id" varchar NOT NULL,
	"body" text NOT NULL,
	"attachments" text[] DEFAULT '{}',
	"is_read" boolean DEFAULT false NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "contractor_availability" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"contractor_id" varchar NOT NULL,
	"day_of_week" integer NOT NULL,
	"start_time" varchar NOT NULL,
	"end_time" varchar NOT NULL,
	"is_active" boolean DEFAULT true,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "contractor_blackouts" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"contractor_id" varchar NOT NULL,
	"start_date" timestamp NOT NULL,
	"end_date" timestamp NOT NULL,
	"reason" varchar,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "depreciation_assets" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"property_id" varchar,
	"asset_type" "asset_type" NOT NULL,
	"name" varchar NOT NULL,
	"description" text,
	"original_cost" numeric(12, 2) NOT NULL,
	"adjusted_basis" numeric(12, 2) NOT NULL,
	"in_service_date" timestamp NOT NULL,
	"recovery_period" numeric(4, 1) NOT NULL,
	"depreciation_method" "depreciation_method" DEFAULT 'straight_line' NOT NULL,
	"convention" varchar DEFAULT 'mid_month' NOT NULL,
	"bonus_depreciation_percent" numeric(5, 2) DEFAULT '0',
	"section179_taken" numeric(10, 2) DEFAULT '0',
	"is_active" boolean DEFAULT true,
	"disposal_date" timestamp,
	"disposal_amount" numeric(12, 2),
	"notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "depreciation_schedules" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"asset_id" varchar NOT NULL,
	"tax_year" integer NOT NULL,
	"current_year_depreciation" numeric(10, 2) NOT NULL,
	"accumulated_depreciation" numeric(12, 2) NOT NULL,
	"remaining_basis" numeric(12, 2) NOT NULL,
	"calculation_method" varchar NOT NULL,
	"months_in_service" integer NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "duration_learning_logs" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" varchar NOT NULL,
	"category" varchar NOT NULL,
	"estimated_duration" varchar,
	"actual_duration" integer,
	"accuracy_score" numeric(3, 2),
	"contractor_id" varchar,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "equipment" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"property_id" varchar NOT NULL,
	"unit_id" varchar,
	"equipment_type" varchar NOT NULL,
	"install_year" integer NOT NULL,
	"manufacturer" varchar,
	"model" varchar,
	"custom_lifespan_years" integer,
	"use_climate_adjustment" boolean DEFAULT true,
	"replacement_cost" numeric(12, 2),
	"condition" varchar,
	"notes" text,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "equipment_failures" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"equipment_type" varchar NOT NULL,
	"manufacturer" varchar,
	"model" varchar,
	"year_installed" integer,
	"property_id" varchar,
	"unit_id" varchar,
	"failure_date" timestamp NOT NULL,
	"description" text,
	"repair_cost" numeric(10, 2),
	"was_replaced" boolean DEFAULT false,
	"case_id" varchar,
	"age_at_failure" integer,
	"season_of_failure" varchar,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "leases" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"unit_id" varchar NOT NULL,
	"tenant_group_id" varchar NOT NULL,
	"start_date" timestamp NOT NULL,
	"end_date" timestamp NOT NULL,
	"rent" numeric(10, 2) NOT NULL,
	"deposit" numeric(10, 2),
	"due_day" integer DEFAULT 1,
	"late_fee_rule_json" jsonb,
	"status" "lease_status" DEFAULT 'Active',
	"auto_renew_enabled" boolean DEFAULT false,
	"expiration_reminder_months" integer DEFAULT 3,
	"renewal_reminder_enabled" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "maintenance_reminders" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"asset_id" varchar NOT NULL,
	"template_id" varchar,
	"due_at" timestamp NOT NULL,
	"status" "maintenance_reminder_status" DEFAULT 'Pending',
	"completed_at" timestamp,
	"notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "maintenance_templates" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"category" "asset_category" NOT NULL,
	"name" varchar NOT NULL,
	"cadence_days" integer NOT NULL,
	"default_notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "message_threads" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"subject" varchar,
	"is_direct" boolean DEFAULT true NOT NULL,
	"last_message_at" timestamp,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "messages" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"thread_id" varchar NOT NULL,
	"user_id" varchar NOT NULL,
	"content" text NOT NULL,
	"attachments" text[],
	"is_internal" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "notifications" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" varchar NOT NULL,
	"title" varchar NOT NULL,
	"message" text NOT NULL,
	"type" varchar DEFAULT 'info',
	"is_read" boolean DEFAULT false,
	"metadata" jsonb,
	"target_role" varchar,
	"target_name" varchar,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "organization_members" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"user_id" varchar NOT NULL,
	"role" varchar DEFAULT 'admin' NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "organizations" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" varchar NOT NULL,
	"owner_id" varchar NOT NULL,
	"timezone" varchar DEFAULT 'America/New_York',
	"scheduling_mode" "scheduling_mode" DEFAULT 'contractor_first',
	"default_access_approval_hours" integer DEFAULT 24,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "ownership_entities" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"type" "ownership_entity_type" NOT NULL,
	"name" varchar NOT NULL,
	"state" varchar,
	"ein" varchar,
	"registered_agent" varchar,
	"renewal_month" integer,
	"notes" text,
	"status" varchar DEFAULT 'Active' NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "predictive_insights" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"insight_type" varchar NOT NULL,
	"equipment_type" varchar,
	"property_id" varchar,
	"unit_id" varchar,
	"contractor_id" varchar,
	"prediction" text NOT NULL,
	"confidence" numeric(3, 2),
	"predicted_date" timestamp,
	"estimated_cost" numeric(10, 2),
	"based_on_data_points" integer,
	"reasoning" text,
	"recommendations" text[] DEFAULT '{}',
	"is_active" boolean DEFAULT true,
	"was_dismissed" boolean DEFAULT false,
	"dismissed_reason" text,
	"did_occur" boolean,
	"actual_date" timestamp,
	"actual_cost" numeric(10, 2),
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "properties" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"name" varchar NOT NULL,
	"type" "property_type" NOT NULL,
	"street" varchar NOT NULL,
	"city" varchar NOT NULL,
	"state" varchar NOT NULL,
	"zip_code" varchar NOT NULL,
	"country" varchar DEFAULT 'US',
	"year_built" integer,
	"sqft" integer,
	"hoa_name" varchar,
	"hoa_contact" varchar,
	"notes" text,
	"building_hvac_brand" varchar,
	"building_hvac_model" varchar,
	"building_hvac_year" integer,
	"building_hvac_lifetime" integer,
	"building_hvac_reminder" boolean DEFAULT false,
	"building_hvac_location" varchar,
	"building_water_brand" varchar,
	"building_water_model" varchar,
	"building_water_year" integer,
	"building_water_lifetime" integer,
	"building_water_reminder" boolean DEFAULT false,
	"building_water_location" varchar,
	"building_water_shutoff" varchar,
	"building_electrical_panel" varchar,
	"building_equipment_notes" text,
	"property_value" numeric(12, 2),
	"auto_appreciation" boolean DEFAULT false,
	"appreciation_rate" numeric(4, 2),
	"value_entry_date" timestamp,
	"monthly_mortgage" numeric(10, 2),
	"interest_rate" numeric(5, 3),
	"purchase_price" numeric(12, 2),
	"down_payment" numeric(12, 2),
	"acquisition_date" timestamp,
	"mortgage_start_date" timestamp,
	"monthly_mortgage_2" numeric(10, 2),
	"interest_rate_2" numeric(5, 3),
	"mortgage_start_date_2" timestamp,
	"sale_date" timestamp,
	"sale_price" numeric(12, 2),
	"status" varchar DEFAULT 'Active' NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "property_ownerships" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"property_id" varchar NOT NULL,
	"entity_id" varchar NOT NULL,
	"percent" numeric(5, 2) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "proposal_slots" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"proposal_id" varchar NOT NULL,
	"slot_number" integer NOT NULL,
	"start_time" timestamp NOT NULL,
	"end_time" timestamp NOT NULL,
	"is_available_for_tenant" boolean DEFAULT true,
	"conflict_reason" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "proposed_appointment_slots" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" varchar NOT NULL,
	"contractor_id" varchar NOT NULL,
	"proposed_start_at" timestamp with time zone NOT NULL,
	"proposed_end_at" timestamp with time zone NOT NULL,
	"status" "proposed_slot_status" DEFAULT 'Pending',
	"notes" text,
	"slot_order" integer DEFAULT 1,
	"decline_reason" text,
	"selected_at" timestamp with time zone,
	"created_appointment_id" varchar,
	"created_at" timestamp with time zone DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "regulatory_rules" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"entity_id" varchar NOT NULL,
	"name" varchar NOT NULL,
	"cron_text" varchar,
	"month" integer,
	"day" integer,
	"notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "reminders" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"scope" "reminder_scope",
	"scope_id" varchar,
	"entity_id" varchar,
	"title" varchar NOT NULL,
	"type" "reminder_type",
	"due_at" timestamp NOT NULL,
	"lead_days" integer DEFAULT 0,
	"channels" "reminder_channel"[] DEFAULT ARRAY['inapp']::reminder_channel[],
	"payload_json" jsonb,
	"status" "reminder_status" DEFAULT 'Pending',
	"sent_at" timestamp,
	"completed_at" timestamp,
	"is_recurring" boolean DEFAULT false,
	"recurring_frequency" varchar,
	"recurring_interval" integer DEFAULT 1,
	"recurring_end_date" timestamp,
	"parent_recurring_id" varchar,
	"is_bulk_entry" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "rent_payments" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"lease_id" varchar NOT NULL,
	"transaction_id" varchar,
	"amount" numeric(10, 2) NOT NULL,
	"payment_date" timestamp NOT NULL,
	"due_date" timestamp NOT NULL,
	"is_late" boolean DEFAULT false,
	"late_fee" numeric(10, 2),
	"notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "reschedule_proposed_slots" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"reschedule_request_id" varchar NOT NULL,
	"proposed_start_at" timestamp NOT NULL,
	"proposed_end_at" timestamp NOT NULL,
	"slot_number" integer NOT NULL,
	"is_selected" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "reschedule_requests" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"appointment_id" varchar NOT NULL,
	"requested_by" varchar NOT NULL,
	"reason" text,
	"status" "reschedule_request_status" DEFAULT 'Pending',
	"created_at" timestamp DEFAULT now(),
	"responded_at" timestamp
);
--> statement-breakpoint
CREATE TABLE "sessions" (
	"sid" varchar PRIMARY KEY NOT NULL,
	"sess" jsonb NOT NULL,
	"expire" timestamp NOT NULL
);
--> statement-breakpoint
CREATE TABLE "smart_cases" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"unit_id" varchar,
	"property_id" varchar,
	"title" varchar NOT NULL,
	"description" text,
	"status" "case_status" DEFAULT 'New',
	"priority" "case_priority" DEFAULT 'Medium',
	"category" varchar,
	"ai_triage_json" jsonb,
	"estimated_cost" numeric(10, 2),
	"actual_cost" numeric(10, 2),
	"assigned_contractor_id" varchar,
	"scheduled_start_at" timestamp,
	"scheduled_end_at" timestamp,
	"estimated_duration" varchar,
	"ai_suggested_time" timestamp,
	"ai_suggested_duration_minutes" integer,
	"ai_time_confidence" numeric(3, 2),
	"ai_reasoning_notes" text,
	"triage_conversation_id" varchar,
	"reporter_user_id" varchar,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "tenant_groups" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" varchar NOT NULL,
	"property_id" varchar,
	"org_id" varchar NOT NULL,
	"status" varchar DEFAULT 'Active' NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "tenants" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"group_id" varchar,
	"first_name" varchar NOT NULL,
	"last_name" varchar NOT NULL,
	"email" varchar NOT NULL,
	"phone" varchar NOT NULL,
	"emergency_contact" varchar,
	"emergency_phone" varchar,
	"notes" text,
	"status" varchar DEFAULT 'Active' NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "thread_participants" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"thread_id" varchar NOT NULL,
	"user_id" varchar,
	"category_id" varchar,
	"last_read_at" timestamp,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "threads" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"scope" "thread_scope" NOT NULL,
	"scope_id" varchar NOT NULL,
	"title" varchar,
	"is_private" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "transaction_line_items" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"transaction_id" varchar NOT NULL,
	"category" varchar NOT NULL,
	"amount" numeric(10, 2) NOT NULL,
	"description" varchar,
	"tax_deductible" boolean DEFAULT true,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "transactions" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"property_id" varchar,
	"unit_id" varchar,
	"entity_id" varchar,
	"type" "transaction_type" NOT NULL,
	"scope" varchar DEFAULT 'property',
	"amount" numeric(10, 2) NOT NULL,
	"description" varchar NOT NULL,
	"category" varchar,
	"date" timestamp NOT NULL,
	"is_date_range" boolean DEFAULT false,
	"end_date" timestamp,
	"vendor_id" varchar,
	"receipt_url" varchar,
	"notes" text,
	"is_recurring" boolean DEFAULT false,
	"recurring_frequency" varchar,
	"recurring_interval" integer DEFAULT 1,
	"recurring_end_date" timestamp,
	"tax_deductible" boolean DEFAULT true,
	"schedule_e_category" "schedule_e_category",
	"is_capitalizable" boolean DEFAULT false,
	"depreciation_asset_id" varchar,
	"tax_year" integer,
	"parent_recurring_id" varchar,
	"is_bulk_entry" boolean DEFAULT false,
	"payment_status" "payment_status" DEFAULT 'Paid',
	"paid_amount" numeric(10, 2),
	"is_amortized" boolean DEFAULT false NOT NULL,
	"amortization_years" integer,
	"amortization_start_date" timestamp,
	"amortization_method" varchar DEFAULT 'straight_line' NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "triage_conversations" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"user_id" varchar NOT NULL,
	"property_id" varchar,
	"unit_id" varchar,
	"status" varchar DEFAULT 'active',
	"case_created" boolean DEFAULT false,
	"created_case_id" varchar,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "triage_messages" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"conversation_id" varchar NOT NULL,
	"role" varchar NOT NULL,
	"content" text NOT NULL,
	"media_urls" text[],
	"metadata" jsonb,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "unit_appliances" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"unit_id" varchar NOT NULL,
	"name" varchar NOT NULL,
	"manufacturer" varchar,
	"model" varchar,
	"year" integer,
	"expected_lifetime" integer,
	"alert_before_expiry" integer,
	"notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "units" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"property_id" varchar NOT NULL,
	"label" varchar NOT NULL,
	"bedrooms" integer,
	"bathrooms" numeric(3, 1),
	"sqft" integer,
	"floor" integer,
	"rent_amount" numeric(10, 2),
	"deposit" numeric(10, 2),
	"notes" text,
	"hvac_brand" varchar,
	"hvac_model" varchar,
	"hvac_year" integer,
	"hvac_lifetime" integer,
	"hvac_reminder" boolean DEFAULT false,
	"water_heater_brand" varchar,
	"water_heater_model" varchar,
	"water_heater_year" integer,
	"water_heater_lifetime" integer,
	"water_heater_reminder" boolean DEFAULT false,
	"appliance_notes" text,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "user_categories" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"name" varchar NOT NULL,
	"description" text,
	"color" varchar DEFAULT '#0080FF',
	"icon" varchar DEFAULT 'Users',
	"is_active" boolean DEFAULT true NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "user_category_members" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"category_id" varchar NOT NULL,
	"user_id" varchar NOT NULL,
	"display_role" varchar,
	"is_active" boolean DEFAULT true NOT NULL,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"email" varchar,
	"first_name" varchar,
	"last_name" varchar,
	"profile_image_url" varchar,
	"phone" varchar,
	"bio" text,
	"created_at" timestamp DEFAULT now(),
	"updated_at" timestamp DEFAULT now(),
	CONSTRAINT "users_email_unique" UNIQUE("email")
);
--> statement-breakpoint
CREATE TABLE "vendors" (
	"id" varchar PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"org_id" varchar NOT NULL,
	"user_id" varchar,
	"name" varchar NOT NULL,
	"category" varchar,
	"phone" varchar NOT NULL,
	"email" varchar NOT NULL,
	"address" text,
	"rating" numeric(3, 2),
	"notes" text,
	"is_preferred" boolean DEFAULT false,
	"vendor_type" "vendor_type" DEFAULT 'individual',
	"w9_on_file" boolean DEFAULT false,
	"tax_exempt" boolean DEFAULT false,
	"is_active_contractor" boolean DEFAULT false,
	"emergency_available" boolean DEFAULT false,
	"estimated_hourly_rate" numeric(10, 2),
	"max_jobs_per_day" integer DEFAULT 3,
	"response_time_hours" integer DEFAULT 24,
	"created_at" timestamp DEFAULT now()
);
--> statement-breakpoint
ALTER TABLE "appointment_proposals" ADD CONSTRAINT "appointment_proposals_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointment_proposals" ADD CONSTRAINT "appointment_proposals_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointment_proposals" ADD CONSTRAINT "appointment_proposals_admin_approved_by_users_id_fk" FOREIGN KEY ("admin_approved_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_proposed_by_users_id_fk" FOREIGN KEY ("proposed_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "approval_policies" ADD CONSTRAINT "approval_policies_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "asset_extracts" ADD CONSTRAINT "asset_extracts_asset_id_assets_id_fk" FOREIGN KEY ("asset_id") REFERENCES "public"."assets"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "assets" ADD CONSTRAINT "assets_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "assets" ADD CONSTRAINT "assets_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cam_categories" ADD CONSTRAINT "cam_categories_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cam_entries" ADD CONSTRAINT "cam_entries_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cam_entries" ADD CONSTRAINT "cam_entries_category_id_cam_categories_id_fk" FOREIGN KEY ("category_id") REFERENCES "public"."cam_categories"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cam_entries" ADD CONSTRAINT "cam_entries_transaction_id_transactions_id_fk" FOREIGN KEY ("transaction_id") REFERENCES "public"."transactions"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "case_events" ADD CONSTRAINT "case_events_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "case_media" ADD CONSTRAINT "case_media_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_messages" ADD CONSTRAINT "channel_messages_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_messages" ADD CONSTRAINT "channel_messages_tenant_id_tenants_id_fk" FOREIGN KEY ("tenant_id") REFERENCES "public"."tenants"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_messages" ADD CONSTRAINT "channel_messages_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_messages" ADD CONSTRAINT "channel_messages_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_messages" ADD CONSTRAINT "channel_messages_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_messages" ADD CONSTRAINT "channel_messages_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "channel_settings" ADD CONSTRAINT "channel_settings_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_thread_id_message_threads_id_fk" FOREIGN KEY ("thread_id") REFERENCES "public"."message_threads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_sender_id_users_id_fk" FOREIGN KEY ("sender_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "contractor_availability" ADD CONSTRAINT "contractor_availability_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "contractor_blackouts" ADD CONSTRAINT "contractor_blackouts_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "depreciation_assets" ADD CONSTRAINT "depreciation_assets_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "depreciation_assets" ADD CONSTRAINT "depreciation_assets_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "depreciation_schedules" ADD CONSTRAINT "depreciation_schedules_asset_id_depreciation_assets_id_fk" FOREIGN KEY ("asset_id") REFERENCES "public"."depreciation_assets"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "duration_learning_logs" ADD CONSTRAINT "duration_learning_logs_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "duration_learning_logs" ADD CONSTRAINT "duration_learning_logs_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment" ADD CONSTRAINT "equipment_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment_failures" ADD CONSTRAINT "equipment_failures_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment_failures" ADD CONSTRAINT "equipment_failures_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment_failures" ADD CONSTRAINT "equipment_failures_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "equipment_failures" ADD CONSTRAINT "equipment_failures_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leases" ADD CONSTRAINT "leases_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leases" ADD CONSTRAINT "leases_tenant_group_id_tenant_groups_id_fk" FOREIGN KEY ("tenant_group_id") REFERENCES "public"."tenant_groups"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "maintenance_reminders" ADD CONSTRAINT "maintenance_reminders_asset_id_assets_id_fk" FOREIGN KEY ("asset_id") REFERENCES "public"."assets"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "maintenance_reminders" ADD CONSTRAINT "maintenance_reminders_template_id_maintenance_templates_id_fk" FOREIGN KEY ("template_id") REFERENCES "public"."maintenance_templates"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "message_threads" ADD CONSTRAINT "message_threads_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "messages" ADD CONSTRAINT "messages_thread_id_threads_id_fk" FOREIGN KEY ("thread_id") REFERENCES "public"."threads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "messages" ADD CONSTRAINT "messages_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "organization_members" ADD CONSTRAINT "organization_members_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "organization_members" ADD CONSTRAINT "organization_members_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "organizations" ADD CONSTRAINT "organizations_owner_id_users_id_fk" FOREIGN KEY ("owner_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ownership_entities" ADD CONSTRAINT "ownership_entities_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "predictive_insights" ADD CONSTRAINT "predictive_insights_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "predictive_insights" ADD CONSTRAINT "predictive_insights_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "predictive_insights" ADD CONSTRAINT "predictive_insights_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "predictive_insights" ADD CONSTRAINT "predictive_insights_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "properties" ADD CONSTRAINT "properties_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "property_ownerships" ADD CONSTRAINT "property_ownerships_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "property_ownerships" ADD CONSTRAINT "property_ownerships_entity_id_ownership_entities_id_fk" FOREIGN KEY ("entity_id") REFERENCES "public"."ownership_entities"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "proposal_slots" ADD CONSTRAINT "proposal_slots_proposal_id_appointment_proposals_id_fk" FOREIGN KEY ("proposal_id") REFERENCES "public"."appointment_proposals"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "proposed_appointment_slots" ADD CONSTRAINT "proposed_appointment_slots_case_id_smart_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "proposed_appointment_slots" ADD CONSTRAINT "proposed_appointment_slots_contractor_id_vendors_id_fk" FOREIGN KEY ("contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "proposed_appointment_slots" ADD CONSTRAINT "proposed_appointment_slots_created_appointment_id_appointments_id_fk" FOREIGN KEY ("created_appointment_id") REFERENCES "public"."appointments"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "regulatory_rules" ADD CONSTRAINT "regulatory_rules_entity_id_ownership_entities_id_fk" FOREIGN KEY ("entity_id") REFERENCES "public"."ownership_entities"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reminders" ADD CONSTRAINT "reminders_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reminders" ADD CONSTRAINT "reminders_entity_id_ownership_entities_id_fk" FOREIGN KEY ("entity_id") REFERENCES "public"."ownership_entities"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "rent_payments" ADD CONSTRAINT "rent_payments_lease_id_leases_id_fk" FOREIGN KEY ("lease_id") REFERENCES "public"."leases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "rent_payments" ADD CONSTRAINT "rent_payments_transaction_id_transactions_id_fk" FOREIGN KEY ("transaction_id") REFERENCES "public"."transactions"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reschedule_proposed_slots" ADD CONSTRAINT "reschedule_proposed_slots_reschedule_request_id_reschedule_requests_id_fk" FOREIGN KEY ("reschedule_request_id") REFERENCES "public"."reschedule_requests"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reschedule_requests" ADD CONSTRAINT "reschedule_requests_appointment_id_appointments_id_fk" FOREIGN KEY ("appointment_id") REFERENCES "public"."appointments"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "reschedule_requests" ADD CONSTRAINT "reschedule_requests_requested_by_users_id_fk" FOREIGN KEY ("requested_by") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "smart_cases" ADD CONSTRAINT "smart_cases_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "smart_cases" ADD CONSTRAINT "smart_cases_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "smart_cases" ADD CONSTRAINT "smart_cases_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "smart_cases" ADD CONSTRAINT "smart_cases_assigned_contractor_id_vendors_id_fk" FOREIGN KEY ("assigned_contractor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "smart_cases" ADD CONSTRAINT "smart_cases_reporter_user_id_users_id_fk" FOREIGN KEY ("reporter_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tenant_groups" ADD CONSTRAINT "tenant_groups_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tenant_groups" ADD CONSTRAINT "tenant_groups_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tenants" ADD CONSTRAINT "tenants_group_id_tenant_groups_id_fk" FOREIGN KEY ("group_id") REFERENCES "public"."tenant_groups"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "thread_participants" ADD CONSTRAINT "thread_participants_thread_id_message_threads_id_fk" FOREIGN KEY ("thread_id") REFERENCES "public"."message_threads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "thread_participants" ADD CONSTRAINT "thread_participants_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "thread_participants" ADD CONSTRAINT "thread_participants_category_id_user_categories_id_fk" FOREIGN KEY ("category_id") REFERENCES "public"."user_categories"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "threads" ADD CONSTRAINT "threads_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transaction_line_items" ADD CONSTRAINT "transaction_line_items_transaction_id_transactions_id_fk" FOREIGN KEY ("transaction_id") REFERENCES "public"."transactions"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_entity_id_ownership_entities_id_fk" FOREIGN KEY ("entity_id") REFERENCES "public"."ownership_entities"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_vendor_id_vendors_id_fk" FOREIGN KEY ("vendor_id") REFERENCES "public"."vendors"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_depreciation_asset_id_depreciation_assets_id_fk" FOREIGN KEY ("depreciation_asset_id") REFERENCES "public"."depreciation_assets"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "triage_conversations" ADD CONSTRAINT "triage_conversations_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "triage_conversations" ADD CONSTRAINT "triage_conversations_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "triage_conversations" ADD CONSTRAINT "triage_conversations_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "triage_conversations" ADD CONSTRAINT "triage_conversations_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "triage_conversations" ADD CONSTRAINT "triage_conversations_created_case_id_smart_cases_id_fk" FOREIGN KEY ("created_case_id") REFERENCES "public"."smart_cases"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "triage_messages" ADD CONSTRAINT "triage_messages_conversation_id_triage_conversations_id_fk" FOREIGN KEY ("conversation_id") REFERENCES "public"."triage_conversations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "unit_appliances" ADD CONSTRAINT "unit_appliances_unit_id_units_id_fk" FOREIGN KEY ("unit_id") REFERENCES "public"."units"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "units" ADD CONSTRAINT "units_property_id_properties_id_fk" FOREIGN KEY ("property_id") REFERENCES "public"."properties"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_categories" ADD CONSTRAINT "user_categories_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_category_members" ADD CONSTRAINT "user_category_members_category_id_user_categories_id_fk" FOREIGN KEY ("category_id") REFERENCES "public"."user_categories"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_category_members" ADD CONSTRAINT "user_category_members_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "vendors" ADD CONSTRAINT "vendors_org_id_organizations_id_fk" FOREIGN KEY ("org_id") REFERENCES "public"."organizations"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "vendors" ADD CONSTRAINT "vendors_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "IDX_session_expire" ON "sessions" USING btree ("expire");