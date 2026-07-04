CREATE TYPE "public"."appointment_status" AS ENUM('scheduled', 'cancelled', 'completed');--> statement-breakpoint
CREATE TYPE "public"."call_event_type" AS ENUM('transcript', 'tool_call', 'tool_result', 'status');--> statement-breakpoint
CREATE TYPE "public"."call_queue_status" AS ENUM('pending', 'queued', 'calling', 'completed', 'failed', 'cancelled');--> statement-breakpoint
CREATE TYPE "public"."campaign_lead_status" AS ENUM('pending', 'attempted', 'completed', 'failed', 'excluded');--> statement-breakpoint
CREATE TYPE "public"."campaign_queue_status" AS ENUM('queued', 'processing', 'paused', 'completed', 'failed');--> statement-breakpoint
CREATE TYPE "public"."campaign_status" AS ENUM('draft', 'scheduled', 'running', 'paused', 'completed', 'cancelled', 'archived');--> statement-breakpoint
CREATE TYPE "public"."communication_type" AS ENUM('incoming', 'outgoing');--> statement-breakpoint
CREATE TYPE "public"."deal_stage" AS ENUM('prospect', 'qualified', 'proposal', 'negotiation', 'closed_won', 'closed_lost');--> statement-breakpoint
CREATE TYPE "public"."knowledge_file_status" AS ENUM('processing', 'ready', 'failed');--> statement-breakpoint
CREATE TYPE "public"."knowledge_source_type" AS ENUM('website_url', 'pdf_upload', 'gdoc', 'txt_upload', 'image_upload', 'docx_upload');--> statement-breakpoint
CREATE TYPE "public"."lead_status" AS ENUM('new', 'contacted', 'qualified', 'converted', 'lost');--> statement-breakpoint
CREATE TYPE "public"."phone_number_status" AS ENUM('provisioning', 'active', 'inactive', 'released');--> statement-breakpoint
CREATE TYPE "public"."task_priority" AS ENUM('low', 'medium', 'high', 'urgent');--> statement-breakpoint
CREATE TYPE "public"."task_status" AS ENUM('pending', 'in_progress', 'completed', 'cancelled', 'overdue');--> statement-breakpoint
CREATE TYPE "public"."task_type" AS ENUM('call', 'email', 'follow_up', 'meeting', 'research', 'other');--> statement-breakpoint
CREATE TYPE "public"."team_member_role" AS ENUM('owner', 'member');--> statement-breakpoint
CREATE TYPE "public"."telephony_call_status" AS ENUM('queued', 'ringing', 'in_progress', 'completed', 'failed', 'busy', 'no_answer', 'canceled', 'unknown');--> statement-breakpoint
CREATE TYPE "public"."telephony_provider" AS ENUM('mock', 'twilio', 'telnyx', 'vonage');--> statement-breakpoint
CREATE TYPE "public"."telephony_recording_status" AS ENUM('processing', 'ready', 'failed');--> statement-breakpoint
CREATE TYPE "public"."voice_agent_status" AS ENUM('active', 'inactive', 'training', 'error');--> statement-breakpoint
CREATE TYPE "public"."voice_preset_gender" AS ENUM('male', 'female', 'neutral');--> statement-breakpoint
CREATE TYPE "public"."voice_preset_language" AS ENUM('en', 'es', 'fr', 'de', 'it', 'pt', 'zh', 'hi', 'ar', 'ja');--> statement-breakpoint
CREATE TYPE "public"."voice_session_status" AS ENUM('active', 'completed', 'failed', 'timeout');--> statement-breakpoint
CREATE TABLE "accounts" (
	"id" varchar(36) PRIMARY KEY NOT NULL,
	"user_id" varchar(21) NOT NULL,
	"account_id" text NOT NULL,
	"provider_id" text NOT NULL,
	"access_token" text,
	"refresh_token" text,
	"access_token_expires_at" timestamp,
	"refresh_token_expires_at" timestamp,
	"scope" text,
	"id_token" text,
	"password" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "admin_activity_logs" (
	"id" serial PRIMARY KEY NOT NULL,
	"admin_user_id" varchar(255) NOT NULL,
	"action_type" varchar(100) NOT NULL,
	"target_table" varchar(100),
	"target_id" varchar(255),
	"action_details" jsonb,
	"ip_address" varchar(45),
	"user_agent" text,
	"session_id" varchar(255),
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "admin_sessions" (
	"id" serial PRIMARY KEY NOT NULL,
	"admin_user_id" varchar(255) NOT NULL,
	"session_id" varchar(255) NOT NULL,
	"ip_address" varchar(45),
	"user_agent" text,
	"login_at" timestamp DEFAULT now() NOT NULL,
	"last_activity_at" timestamp DEFAULT now() NOT NULL,
	"logout_at" timestamp,
	"is_active" boolean DEFAULT true,
	"expires_at" timestamp NOT NULL,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	CONSTRAINT "admin_sessions_session_id_unique" UNIQUE("session_id")
);
--> statement-breakpoint
CREATE TABLE "admin_settings" (
	"id" serial PRIMARY KEY NOT NULL,
	"setting_key" varchar(100) NOT NULL,
	"setting_value" jsonb,
	"description" text,
	"is_active" boolean DEFAULT true,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"created_by" varchar(255) NOT NULL,
	CONSTRAINT "admin_settings_setting_key_unique" UNIQUE("setting_key")
);
--> statement-breakpoint
CREATE TABLE "agent_knowledge" (
	"id" serial PRIMARY KEY NOT NULL,
	"agent_id" integer NOT NULL,
	"knowledge_source_id" integer
);
--> statement-breakpoint
CREATE TABLE "agent_roles" (
	"id" serial PRIMARY KEY NOT NULL,
	"role_name" varchar(100) NOT NULL,
	"display_name" varchar(100) NOT NULL,
	"description" text NOT NULL,
	"icon" varchar(50) NOT NULL,
	"system_prompt" text NOT NULL,
	"conversation_style" text NOT NULL,
	"industry_focus" text,
	"sample_conversation" text,
	"default_functions" jsonb DEFAULT '[]'::jsonb,
	"default_configuration" jsonb DEFAULT '{}'::jsonb,
	"first_message_template" text,
	"is_active" boolean DEFAULT true,
	"sort_order" integer DEFAULT 0,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "agent_roles_role_name_unique" UNIQUE("role_name")
);
--> statement-breakpoint
CREATE TABLE "appointments" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer,
	"team_id" varchar(21) NOT NULL,
	"title" varchar(255) NOT NULL,
	"description" text,
	"start_time" timestamp NOT NULL,
	"end_time" timestamp NOT NULL,
	"location" varchar(255),
	"status" "appointment_status" DEFAULT 'scheduled',
	"cal_event_id" varchar(255),
	"cal_booking_id" varchar(255),
	"completed" boolean DEFAULT false,
	"notes" text,
	"created_by_user_id" varchar(21),
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "audit_logs" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"actor_user_id" varchar(21),
	"action" varchar(100) NOT NULL,
	"entity_type" varchar(100) NOT NULL,
	"entity_id" varchar(255),
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "call_events" (
	"id" serial PRIMARY KEY NOT NULL,
	"call_id" integer NOT NULL,
	"type" "call_event_type" NOT NULL,
	"payload" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "call_queue" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"campaign_id" integer,
	"agent_id" integer,
	"voice_agent_id" integer,
	"status" "call_queue_status" DEFAULT 'pending',
	"priority" integer DEFAULT 0,
	"scheduled_time" timestamp,
	"instructions" text,
	"phone_number" varchar(50),
	"started_at" timestamp,
	"completed_at" timestamp,
	"retry_count" integer DEFAULT 0,
	"max_retries" integer DEFAULT 3,
	"retry_interval" integer DEFAULT 60,
	"last_error" text,
	"call_result" jsonb DEFAULT '{}'::jsonb,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "call_recordings" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"call_id" integer NOT NULL,
	"telephony_call_id" integer,
	"provider" "telephony_provider" NOT NULL,
	"provider_recording_id" varchar(255),
	"recording_url" varchar(1024),
	"storage_key" varchar(1024),
	"status" "telephony_recording_status" DEFAULT 'processing' NOT NULL,
	"duration" integer,
	"channels" integer,
	"recorded_at" timestamp,
	"expires_at" timestamp,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL,
	CONSTRAINT "call_recordings_provider_recording_unique" UNIQUE("provider","provider_recording_id")
);
--> statement-breakpoint
CREATE TABLE "calls" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer,
	"team_id" varchar(21) NOT NULL,
	"agent_id" integer,
	"campaign_id" integer,
	"direction" "communication_type",
	"type" "communication_type" NOT NULL,
	"duration" integer,
	"start_time" timestamp NOT NULL,
	"end_time" timestamp,
	"session_id" varchar(255),
	"summary" text,
	"transcript" text,
	"recording_url" varchar(1024),
	"status" varchar(50),
	"sentiment" varchar(20),
	"cost" numeric(10, 4),
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "campaign_leads" (
	"id" serial PRIMARY KEY NOT NULL,
	"campaign_id" integer NOT NULL,
	"lead_id" integer NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"status" "campaign_lead_status" DEFAULT 'pending',
	"priority" integer DEFAULT 0,
	"assigned_at" timestamp DEFAULT now() NOT NULL,
	"last_attempt_at" timestamp,
	"next_attempt_at" timestamp,
	"attempt_count" integer DEFAULT 0,
	"max_attempts" integer DEFAULT 3,
	"notes" text,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"completed_at" timestamp,
	"excluded_at" timestamp,
	"exclude_reason" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "campaign_queue" (
	"id" serial PRIMARY KEY NOT NULL,
	"campaign_id" integer NOT NULL,
	"campaign_lead_id" integer NOT NULL,
	"status" "campaign_queue_status" DEFAULT 'queued',
	"priority" integer DEFAULT 0,
	"scheduled_time" timestamp NOT NULL,
	"started_at" timestamp,
	"completed_at" timestamp,
	"retry_count" integer DEFAULT 0,
	"max_retries" integer DEFAULT 3,
	"retry_interval" integer DEFAULT 60,
	"last_error" text,
	"call_result" jsonb DEFAULT '{}'::jsonb,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "campaign_runs" (
	"id" serial PRIMARY KEY NOT NULL,
	"campaign_id" integer NOT NULL,
	"status" varchar(50) NOT NULL,
	"started_at" timestamp DEFAULT now() NOT NULL,
	"ended_at" timestamp,
	"stats" jsonb DEFAULT '{}'::jsonb
);
--> statement-breakpoint
CREATE TABLE "campaigns" (
	"id" serial PRIMARY KEY NOT NULL,
	"name" varchar(255) NOT NULL,
	"description" text,
	"team_id" varchar(21) NOT NULL,
	"start_date" timestamp,
	"end_date" timestamp,
	"status" "campaign_status" DEFAULT 'draft',
	"voice_agent_id" integer,
	"campaign_settings" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"created_by_user_id" varchar(21),
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "communication_logs" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer NOT NULL,
	"type" "communication_type" NOT NULL,
	"method" varchar(50) NOT NULL,
	"status" varchar(50) NOT NULL,
	"details" jsonb DEFAULT '{}'::jsonb,
	"related_record_id" integer,
	"related_record_type" varchar(50),
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "crm_external_records" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"provider" varchar(50) NOT NULL,
	"entity_type" varchar(50) NOT NULL,
	"entity_id" integer NOT NULL,
	"external_id" varchar(255) NOT NULL,
	"external_parent_id" varchar(255),
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "crm_external_records_team_provider_entity_unique" UNIQUE("team_id","provider","entity_type","entity_id"),
	CONSTRAINT "crm_external_records_team_provider_external_unique" UNIQUE("team_id","provider","external_id")
);
--> statement-breakpoint
CREATE TABLE "knowledge_base_documents" (
	"id" serial PRIMARY KEY NOT NULL,
	"source_id" integer,
	"content_chunk" text NOT NULL,
	"chunk_type" text DEFAULT 'text' NOT NULL,
	"text_embedding_model" text DEFAULT 'voyage-3.5' NOT NULL,
	"text_embedding" vector(1024),
	"multimodal_embedding_model" text,
	"multimodal_embedding" vector(1024),
	"hyde_embedding" vector(1024),
	"hyde_queries" jsonb,
	"visual_context" text,
	"bounding_box" jsonb,
	"page_number" integer,
	"processing_metadata" jsonb,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "knowledge_base_sources" (
	"id" serial PRIMARY KEY NOT NULL,
	"name" text NOT NULL,
	"type" text NOT NULL,
	"uri" text NOT NULL,
	"processing_options" jsonb,
	"last_indexed_at" timestamp,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "knowledge_chunks" (
	"id" serial PRIMARY KEY NOT NULL,
	"file_id" integer NOT NULL,
	"content_chunk" text NOT NULL,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "knowledge_files" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"source_id" integer NOT NULL,
	"filename" varchar(255) NOT NULL,
	"content_type" varchar(100),
	"size" integer,
	"r2_key" varchar(512),
	"openai_file_id" varchar(255),
	"vector_store_id" varchar(255),
	"status" "knowledge_file_status" DEFAULT 'processing',
	"extracted_text_preview" text,
	"last_error" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "knowledge_sources" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"name" varchar(255) NOT NULL,
	"type" "knowledge_source_type" NOT NULL,
	"uri" text NOT NULL,
	"status" varchar(20) DEFAULT 'active',
	"last_indexed_at" timestamp,
	"created_by_user_id" varchar(21),
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_interactions" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer NOT NULL,
	"interaction_type" varchar(100) NOT NULL,
	"source" varchar(100) NOT NULL,
	"source_id" varchar(255),
	"old_value" jsonb,
	"new_value" jsonb,
	"metadata" jsonb,
	"user_id" varchar(255) NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "lead_notes" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"lead_id" integer NOT NULL,
	"body" text NOT NULL,
	"created_by_user_id" varchar(21),
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "leads" (
	"id" serial PRIMARY KEY NOT NULL,
	"name" varchar(255) NOT NULL,
	"email" varchar(255),
	"phone" varchar(50),
	"score" integer DEFAULT 0,
	"status" "lead_status" DEFAULT 'new',
	"deal_stage" "deal_stage",
	"deal_value" numeric(12, 2),
	"expected_close_date" timestamp,
	"source" varchar(100),
	"notes" text,
	"team_id" varchar(21) NOT NULL,
	"created_by_user_id" varchar(21),
	"assigned_user_id" varchar(21),
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sessions" (
	"id" varchar(36) PRIMARY KEY NOT NULL,
	"user_id" varchar(21) NOT NULL,
	"token" text NOT NULL,
	"expires_at" timestamp NOT NULL,
	"ip_address" text,
	"user_agent" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "sessions_token_unique" UNIQUE("token")
);
--> statement-breakpoint
CREATE TABLE "tasks" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer NOT NULL,
	"title" varchar(200) NOT NULL,
	"description" text,
	"priority" "task_priority" DEFAULT 'medium',
	"status" "task_status" DEFAULT 'pending',
	"task_type" "task_type" DEFAULT 'follow_up',
	"due_date" timestamp,
	"completed_at" timestamp,
	"assigned_to" varchar(255),
	"created_by" varchar(255) NOT NULL,
	"notes" text,
	"metadata" jsonb,
	"user_id" varchar(255) NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "team_integrations" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"provider" varchar(50) NOT NULL,
	"api_key" text,
	"settings" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "team_members" (
	"id" varchar(21) PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"user_id" varchar(21) NOT NULL,
	"role" "team_member_role" DEFAULT 'member' NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "team_phone_numbers" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"provider" "telephony_provider" NOT NULL,
	"phone_number" varchar(50) NOT NULL,
	"label" varchar(120),
	"status" "phone_number_status" DEFAULT 'active' NOT NULL,
	"capabilities" jsonb DEFAULT '{"voice":true}'::jsonb,
	"is_default_outbound" boolean DEFAULT false NOT NULL,
	"assigned_agent_id" integer,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL,
	CONSTRAINT "team_phone_numbers_team_number_unique" UNIQUE("team_id","phone_number")
);
--> statement-breakpoint
CREATE TABLE "teams" (
	"id" varchar(21) PRIMARY KEY NOT NULL,
	"name" varchar(255) NOT NULL,
	"slug" varchar(255) NOT NULL,
	"vector_store_id" varchar(255),
	"created_by_user_id" varchar(21),
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "teams_slug_unique" UNIQUE("slug")
);
--> statement-breakpoint
CREATE TABLE "telephony_calls" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21) NOT NULL,
	"call_id" integer,
	"queue_entry_id" integer,
	"provider" "telephony_provider" NOT NULL,
	"provider_call_id" varchar(255),
	"provider_session_id" varchar(255),
	"direction" "communication_type" DEFAULT 'outgoing',
	"status" "telephony_call_status" DEFAULT 'queued',
	"to_number" varchar(50),
	"from_number" varchar(50),
	"started_at" timestamp,
	"answered_at" timestamp,
	"ended_at" timestamp,
	"duration" integer,
	"recording_status" "telephony_recording_status",
	"recording_url" varchar(1024),
	"last_webhook_at" timestamp,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL,
	CONSTRAINT "telephony_calls_provider_call_unique" UNIQUE("provider","provider_call_id")
);
--> statement-breakpoint
CREATE TABLE "telephony_events" (
	"id" serial PRIMARY KEY NOT NULL,
	"team_id" varchar(21),
	"telephony_call_id" integer,
	"provider" "telephony_provider" NOT NULL,
	"provider_event_id" varchar(255),
	"event_type" varchar(100) NOT NULL,
	"dedupe_key" varchar(255) NOT NULL,
	"signature_valid" boolean DEFAULT false NOT NULL,
	"occurred_at" timestamp,
	"received_at" timestamp DEFAULT now() NOT NULL,
	"processing_status" varchar(30) DEFAULT 'ingested' NOT NULL,
	"processing_error" text,
	"payload" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255),
	CONSTRAINT "telephony_events_dedupe_key_unique" UNIQUE("dedupe_key")
);
--> statement-breakpoint
CREATE TABLE "text_messages" (
	"id" serial PRIMARY KEY NOT NULL,
	"lead_id" integer NOT NULL,
	"type" "communication_type" NOT NULL,
	"content" text NOT NULL,
	"sent_at" timestamp NOT NULL,
	"delivered_at" timestamp,
	"read_at" timestamp,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "tool_calls" (
	"id" serial PRIMARY KEY NOT NULL,
	"tool_call_id" varchar(255) NOT NULL,
	"call_id" varchar(255),
	"session_id" varchar(255),
	"tool_name" varchar(100) NOT NULL,
	"parameters" jsonb,
	"result" jsonb,
	"execution_time" integer,
	"user_id" varchar(255) NOT NULL,
	"ip_address" varchar(45),
	"user_agent" text,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" varchar(21) PRIMARY KEY NOT NULL,
	"name" varchar(255),
	"email" text NOT NULL,
	"email_verified" boolean DEFAULT false NOT NULL,
	"image" text,
	"is_active" boolean DEFAULT true NOT NULL,
	"default_team_id" varchar(21),
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "users_email_unique" UNIQUE("email")
);
--> statement-breakpoint
CREATE TABLE "verifications" (
	"id" varchar(36) PRIMARY KEY NOT NULL,
	"identifier" text NOT NULL,
	"value" text NOT NULL,
	"expires_at" timestamp NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp
);
--> statement-breakpoint
CREATE TABLE "visual_elements" (
	"id" serial PRIMARY KEY NOT NULL,
	"document_id" integer,
	"element_type" text NOT NULL,
	"description" text,
	"extracted_text" text,
	"image_data" text,
	"embedding" vector(1024),
	"bounding_box" jsonb,
	"page_number" integer,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "voice_agent_functions" (
	"id" serial PRIMARY KEY NOT NULL,
	"agent_id" integer NOT NULL,
	"name" varchar(100) NOT NULL,
	"description" text NOT NULL,
	"webhook" varchar(1024) NOT NULL,
	"method" varchar(10) DEFAULT 'POST',
	"headers" jsonb DEFAULT '{}'::jsonb,
	"parameters" jsonb DEFAULT '[]'::jsonb,
	"timeout" integer DEFAULT 30,
	"run_after_call" boolean DEFAULT false,
	"response_mode" varchar(20) DEFAULT 'strict',
	"execute_after_message" boolean DEFAULT true,
	"exclude_session_id" boolean DEFAULT false,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "voice_agents" (
	"id" serial PRIMARY KEY NOT NULL,
	"name" varchar(255) NOT NULL,
	"description" text,
	"team_id" varchar(21) NOT NULL,
	"voice_preset_id" integer,
	"agent_role_id" integer,
	"prompt" text,
	"voice" jsonb,
	"language" varchar(10) DEFAULT 'en',
	"status" "voice_agent_status" DEFAULT 'inactive',
	"configuration" jsonb DEFAULT '{}'::jsonb,
	"first_message" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"created_by_user_id" varchar(21),
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "voice_presets" (
	"id" serial PRIMARY KEY NOT NULL,
	"codename" varchar(100) NOT NULL,
	"display_name" varchar(100) NOT NULL,
	"language" "voice_preset_language" NOT NULL,
	"gender" "voice_preset_gender" NOT NULL,
	"description" text NOT NULL,
	"vapi_voice_id" varchar(255) NOT NULL,
	"vapi_provider" varchar(50) NOT NULL,
	"vapi_model" varchar(100),
	"sample_audio_url" varchar(1024),
	"is_default" boolean DEFAULT false,
	"sort_order" integer DEFAULT 0,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "voice_presets_codename_unique" UNIQUE("codename")
);
--> statement-breakpoint
CREATE TABLE "voice_recordings" (
	"id" serial PRIMARY KEY NOT NULL,
	"session_id" integer NOT NULL,
	"recording_url" varchar(1024) NOT NULL,
	"duration" integer,
	"file_size" integer,
	"format" varchar(20) DEFAULT 'mp3',
	"transcript" text,
	"processing_status" varchar(20) DEFAULT 'pending',
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "voice_sessions" (
	"id" serial PRIMARY KEY NOT NULL,
	"session_id" varchar(255) NOT NULL,
	"agent_id" integer NOT NULL,
	"lead_id" integer,
	"phone_number" varchar(50),
	"direction" "communication_type" NOT NULL,
	"status" "voice_session_status" DEFAULT 'active',
	"start_time" timestamp DEFAULT now() NOT NULL,
	"end_time" timestamp,
	"duration" integer,
	"metadata" jsonb DEFAULT '{}'::jsonb,
	"transcript" text,
	"summary" text,
	"sentiment" varchar(20),
	"recording_url" varchar(1024),
	"cost" numeric(10, 4) DEFAULT '0.0000',
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	"user_id" varchar(255) NOT NULL,
	CONSTRAINT "voice_sessions_session_id_unique" UNIQUE("session_id")
);
--> statement-breakpoint
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agent_knowledge" ADD CONSTRAINT "agent_knowledge_agent_id_voice_agents_id_fk" FOREIGN KEY ("agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "agent_knowledge" ADD CONSTRAINT "agent_knowledge_knowledge_source_id_knowledge_sources_id_fk" FOREIGN KEY ("knowledge_source_id") REFERENCES "public"."knowledge_sources"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_created_by_user_id_users_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_actor_user_id_users_id_fk" FOREIGN KEY ("actor_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_events" ADD CONSTRAINT "call_events_call_id_calls_id_fk" FOREIGN KEY ("call_id") REFERENCES "public"."calls"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_queue" ADD CONSTRAINT "call_queue_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_queue" ADD CONSTRAINT "call_queue_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_queue" ADD CONSTRAINT "call_queue_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_queue" ADD CONSTRAINT "call_queue_agent_id_voice_agents_id_fk" FOREIGN KEY ("agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_queue" ADD CONSTRAINT "call_queue_voice_agent_id_voice_agents_id_fk" FOREIGN KEY ("voice_agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_recordings" ADD CONSTRAINT "call_recordings_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_recordings" ADD CONSTRAINT "call_recordings_call_id_calls_id_fk" FOREIGN KEY ("call_id") REFERENCES "public"."calls"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "call_recordings" ADD CONSTRAINT "call_recordings_telephony_call_id_telephony_calls_id_fk" FOREIGN KEY ("telephony_call_id") REFERENCES "public"."telephony_calls"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "calls" ADD CONSTRAINT "calls_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "calls" ADD CONSTRAINT "calls_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "calls" ADD CONSTRAINT "calls_agent_id_voice_agents_id_fk" FOREIGN KEY ("agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "calls" ADD CONSTRAINT "calls_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_leads" ADD CONSTRAINT "campaign_leads_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_leads" ADD CONSTRAINT "campaign_leads_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_leads" ADD CONSTRAINT "campaign_leads_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_queue" ADD CONSTRAINT "campaign_queue_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_queue" ADD CONSTRAINT "campaign_queue_campaign_lead_id_campaign_leads_id_fk" FOREIGN KEY ("campaign_lead_id") REFERENCES "public"."campaign_leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaign_runs" ADD CONSTRAINT "campaign_runs_campaign_id_campaigns_id_fk" FOREIGN KEY ("campaign_id") REFERENCES "public"."campaigns"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaigns" ADD CONSTRAINT "campaigns_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaigns" ADD CONSTRAINT "campaigns_voice_agent_id_voice_agents_id_fk" FOREIGN KEY ("voice_agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "campaigns" ADD CONSTRAINT "campaigns_created_by_user_id_users_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "communication_logs" ADD CONSTRAINT "communication_logs_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "crm_external_records" ADD CONSTRAINT "crm_external_records_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "knowledge_base_documents" ADD CONSTRAINT "knowledge_base_documents_source_id_knowledge_base_sources_id_fk" FOREIGN KEY ("source_id") REFERENCES "public"."knowledge_base_sources"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "knowledge_chunks" ADD CONSTRAINT "knowledge_chunks_file_id_knowledge_files_id_fk" FOREIGN KEY ("file_id") REFERENCES "public"."knowledge_files"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "knowledge_files" ADD CONSTRAINT "knowledge_files_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "knowledge_files" ADD CONSTRAINT "knowledge_files_source_id_knowledge_sources_id_fk" FOREIGN KEY ("source_id") REFERENCES "public"."knowledge_sources"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "knowledge_sources" ADD CONSTRAINT "knowledge_sources_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "knowledge_sources" ADD CONSTRAINT "knowledge_sources_created_by_user_id_users_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_interactions" ADD CONSTRAINT "lead_interactions_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_notes" ADD CONSTRAINT "lead_notes_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_notes" ADD CONSTRAINT "lead_notes_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lead_notes" ADD CONSTRAINT "lead_notes_created_by_user_id_users_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leads" ADD CONSTRAINT "leads_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leads" ADD CONSTRAINT "leads_created_by_user_id_users_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "leads" ADD CONSTRAINT "leads_assigned_user_id_users_id_fk" FOREIGN KEY ("assigned_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "team_integrations" ADD CONSTRAINT "team_integrations_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "team_members" ADD CONSTRAINT "team_members_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "team_members" ADD CONSTRAINT "team_members_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "team_phone_numbers" ADD CONSTRAINT "team_phone_numbers_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "team_phone_numbers" ADD CONSTRAINT "team_phone_numbers_assigned_agent_id_voice_agents_id_fk" FOREIGN KEY ("assigned_agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "telephony_calls" ADD CONSTRAINT "telephony_calls_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "telephony_calls" ADD CONSTRAINT "telephony_calls_call_id_calls_id_fk" FOREIGN KEY ("call_id") REFERENCES "public"."calls"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "telephony_events" ADD CONSTRAINT "telephony_events_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "telephony_events" ADD CONSTRAINT "telephony_events_telephony_call_id_telephony_calls_id_fk" FOREIGN KEY ("telephony_call_id") REFERENCES "public"."telephony_calls"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "text_messages" ADD CONSTRAINT "text_messages_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "users" ADD CONSTRAINT "users_default_team_id_teams_id_fk" FOREIGN KEY ("default_team_id") REFERENCES "public"."teams"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "visual_elements" ADD CONSTRAINT "visual_elements_document_id_knowledge_base_documents_id_fk" FOREIGN KEY ("document_id") REFERENCES "public"."knowledge_base_documents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_agent_functions" ADD CONSTRAINT "voice_agent_functions_agent_id_voice_agents_id_fk" FOREIGN KEY ("agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_agents" ADD CONSTRAINT "voice_agents_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "public"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_agents" ADD CONSTRAINT "voice_agents_voice_preset_id_voice_presets_id_fk" FOREIGN KEY ("voice_preset_id") REFERENCES "public"."voice_presets"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_agents" ADD CONSTRAINT "voice_agents_agent_role_id_agent_roles_id_fk" FOREIGN KEY ("agent_role_id") REFERENCES "public"."agent_roles"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_agents" ADD CONSTRAINT "voice_agents_created_by_user_id_users_id_fk" FOREIGN KEY ("created_by_user_id") REFERENCES "public"."users"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_recordings" ADD CONSTRAINT "voice_recordings_session_id_voice_sessions_id_fk" FOREIGN KEY ("session_id") REFERENCES "public"."voice_sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_sessions" ADD CONSTRAINT "voice_sessions_agent_id_voice_agents_id_fk" FOREIGN KEY ("agent_id") REFERENCES "public"."voice_agents"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "voice_sessions" ADD CONSTRAINT "voice_sessions_lead_id_leads_id_fk" FOREIGN KEY ("lead_id") REFERENCES "public"."leads"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "accounts_user_id_idx" ON "accounts" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "admin_activity_user_id_idx" ON "admin_activity_logs" USING btree ("admin_user_id");--> statement-breakpoint
CREATE INDEX "admin_activity_action_type_idx" ON "admin_activity_logs" USING btree ("action_type");--> statement-breakpoint
CREATE INDEX "admin_activity_target_table_idx" ON "admin_activity_logs" USING btree ("target_table");--> statement-breakpoint
CREATE INDEX "admin_activity_created_at_idx" ON "admin_activity_logs" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "admin_activity_session_id_idx" ON "admin_activity_logs" USING btree ("session_id");--> statement-breakpoint
CREATE INDEX "admin_sessions_user_id_idx" ON "admin_sessions" USING btree ("admin_user_id");--> statement-breakpoint
CREATE INDEX "admin_sessions_session_id_idx" ON "admin_sessions" USING btree ("session_id");--> statement-breakpoint
CREATE INDEX "admin_sessions_is_active_idx" ON "admin_sessions" USING btree ("is_active");--> statement-breakpoint
CREATE INDEX "admin_sessions_expires_at_idx" ON "admin_sessions" USING btree ("expires_at");--> statement-breakpoint
CREATE INDEX "admin_settings_key_idx" ON "admin_settings" USING btree ("setting_key");--> statement-breakpoint
CREATE INDEX "admin_settings_is_active_idx" ON "admin_settings" USING btree ("is_active");--> statement-breakpoint
CREATE INDEX "admin_settings_created_by_idx" ON "admin_settings" USING btree ("created_by");--> statement-breakpoint
CREATE INDEX "agent_knowledge_agent_id_idx" ON "agent_knowledge" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "agent_knowledge_source_id_idx" ON "agent_knowledge" USING btree ("knowledge_source_id");--> statement-breakpoint
CREATE INDEX "agent_role_name_idx" ON "agent_roles" USING btree ("role_name");--> statement-breakpoint
CREATE INDEX "agent_role_display_name_idx" ON "agent_roles" USING btree ("display_name");--> statement-breakpoint
CREATE INDEX "agent_role_is_active_idx" ON "agent_roles" USING btree ("is_active");--> statement-breakpoint
CREATE INDEX "agent_role_sort_order_idx" ON "agent_roles" USING btree ("sort_order");--> statement-breakpoint
CREATE INDEX "appointment_lead_id_idx" ON "appointments" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "appointment_team_id_idx" ON "appointments" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "appointment_status_idx" ON "appointments" USING btree ("status");--> statement-breakpoint
CREATE INDEX "appointment_cal_event_idx" ON "appointments" USING btree ("cal_event_id");--> statement-breakpoint
CREATE INDEX "appointment_start_time_idx" ON "appointments" USING btree ("start_time");--> statement-breakpoint
CREATE INDEX "appointment_user_id_idx" ON "appointments" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "audit_logs_team_id_idx" ON "audit_logs" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "audit_logs_actor_idx" ON "audit_logs" USING btree ("actor_user_id");--> statement-breakpoint
CREATE INDEX "audit_logs_entity_idx" ON "audit_logs" USING btree ("entity_type");--> statement-breakpoint
CREATE INDEX "audit_logs_created_at_idx" ON "audit_logs" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "call_events_call_id_idx" ON "call_events" USING btree ("call_id");--> statement-breakpoint
CREATE INDEX "call_events_type_idx" ON "call_events" USING btree ("type");--> statement-breakpoint
CREATE INDEX "call_events_created_at_idx" ON "call_events" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "call_queue_lead_id_idx" ON "call_queue" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "call_queue_team_id_idx" ON "call_queue" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "call_queue_campaign_id_idx" ON "call_queue" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "call_queue_agent_id_idx" ON "call_queue" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "call_queue_voice_agent_id_idx" ON "call_queue" USING btree ("voice_agent_id");--> statement-breakpoint
CREATE INDEX "call_queue_status_idx" ON "call_queue" USING btree ("status");--> statement-breakpoint
CREATE INDEX "call_queue_priority_idx" ON "call_queue" USING btree ("priority");--> statement-breakpoint
CREATE INDEX "call_queue_scheduled_time_idx" ON "call_queue" USING btree ("scheduled_time");--> statement-breakpoint
CREATE INDEX "call_queue_ready_idx" ON "call_queue" USING btree ("team_id","status","scheduled_time","priority");--> statement-breakpoint
CREATE INDEX "call_queue_user_id_idx" ON "call_queue" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "call_recordings_team_id_idx" ON "call_recordings" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "call_recordings_call_id_idx" ON "call_recordings" USING btree ("call_id");--> statement-breakpoint
CREATE INDEX "call_recordings_telephony_call_id_idx" ON "call_recordings" USING btree ("telephony_call_id");--> statement-breakpoint
CREATE INDEX "call_recordings_status_idx" ON "call_recordings" USING btree ("status");--> statement-breakpoint
CREATE INDEX "call_recordings_provider_idx" ON "call_recordings" USING btree ("provider");--> statement-breakpoint
CREATE INDEX "call_recordings_provider_recording_id_idx" ON "call_recordings" USING btree ("provider","provider_recording_id");--> statement-breakpoint
CREATE INDEX "call_lead_id_idx" ON "calls" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "call_campaign_id_idx" ON "calls" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "call_team_id_idx" ON "calls" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "call_agent_id_idx" ON "calls" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "call_start_time_idx" ON "calls" USING btree ("start_time");--> statement-breakpoint
CREATE INDEX "call_user_id_idx" ON "calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "campaign_leads_campaign_id_idx" ON "campaign_leads" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "campaign_leads_lead_id_idx" ON "campaign_leads" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "campaign_leads_team_id_idx" ON "campaign_leads" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "campaign_leads_status_idx" ON "campaign_leads" USING btree ("status");--> statement-breakpoint
CREATE INDEX "campaign_leads_priority_idx" ON "campaign_leads" USING btree ("priority");--> statement-breakpoint
CREATE INDEX "campaign_leads_next_attempt_idx" ON "campaign_leads" USING btree ("next_attempt_at");--> statement-breakpoint
CREATE INDEX "campaign_leads_user_id_idx" ON "campaign_leads" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "campaign_leads_unique_idx" ON "campaign_leads" USING btree ("campaign_id","lead_id");--> statement-breakpoint
CREATE INDEX "campaign_queue_campaign_id_idx" ON "campaign_queue" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "campaign_queue_campaign_lead_id_idx" ON "campaign_queue" USING btree ("campaign_lead_id");--> statement-breakpoint
CREATE INDEX "campaign_queue_status_idx" ON "campaign_queue" USING btree ("status");--> statement-breakpoint
CREATE INDEX "campaign_queue_priority_idx" ON "campaign_queue" USING btree ("priority");--> statement-breakpoint
CREATE INDEX "campaign_queue_scheduled_time_idx" ON "campaign_queue" USING btree ("scheduled_time");--> statement-breakpoint
CREATE INDEX "campaign_queue_ready_idx" ON "campaign_queue" USING btree ("campaign_id","status","scheduled_time","priority");--> statement-breakpoint
CREATE INDEX "campaign_queue_retry_count_idx" ON "campaign_queue" USING btree ("retry_count");--> statement-breakpoint
CREATE INDEX "campaign_queue_user_id_idx" ON "campaign_queue" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "campaign_runs_campaign_id_idx" ON "campaign_runs" USING btree ("campaign_id");--> statement-breakpoint
CREATE INDEX "campaign_runs_status_idx" ON "campaign_runs" USING btree ("status");--> statement-breakpoint
CREATE INDEX "campaign_runs_started_at_idx" ON "campaign_runs" USING btree ("started_at");--> statement-breakpoint
CREATE INDEX "campaign_name_idx" ON "campaigns" USING btree ("name");--> statement-breakpoint
CREATE INDEX "campaign_status_idx" ON "campaigns" USING btree ("status");--> statement-breakpoint
CREATE INDEX "campaign_voice_agent_idx" ON "campaigns" USING btree ("voice_agent_id");--> statement-breakpoint
CREATE INDEX "campaign_team_id_idx" ON "campaigns" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "campaign_created_by_idx" ON "campaigns" USING btree ("created_by_user_id");--> statement-breakpoint
CREATE INDEX "campaign_user_id_idx" ON "campaigns" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "communication_logs_lead_id_idx" ON "communication_logs" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "communication_logs_type_idx" ON "communication_logs" USING btree ("type");--> statement-breakpoint
CREATE INDEX "communication_logs_method_idx" ON "communication_logs" USING btree ("method");--> statement-breakpoint
CREATE INDEX "communication_logs_status_idx" ON "communication_logs" USING btree ("status");--> statement-breakpoint
CREATE INDEX "communication_logs_related_record_idx" ON "communication_logs" USING btree ("related_record_id","related_record_type");--> statement-breakpoint
CREATE INDEX "communication_logs_user_id_idx" ON "communication_logs" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "crm_external_records_team_idx" ON "crm_external_records" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "crm_external_records_provider_idx" ON "crm_external_records" USING btree ("provider");--> statement-breakpoint
CREATE INDEX "crm_external_records_entity_idx" ON "crm_external_records" USING btree ("entity_type","entity_id");--> statement-breakpoint
CREATE INDEX "crm_external_records_external_idx" ON "crm_external_records" USING btree ("external_id");--> statement-breakpoint
CREATE INDEX "kb_document_source_id_idx" ON "knowledge_base_documents" USING btree ("source_id");--> statement-breakpoint
CREATE INDEX "kb_document_user_id_idx" ON "knowledge_base_documents" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "kb_document_chunk_type_idx" ON "knowledge_base_documents" USING btree ("chunk_type");--> statement-breakpoint
CREATE INDEX "kb_document_page_number_idx" ON "knowledge_base_documents" USING btree ("page_number");--> statement-breakpoint
CREATE INDEX "kb_document_text_embedding_hnsw_idx" ON "knowledge_base_documents" USING hnsw ("text_embedding" vector_cosine_ops);--> statement-breakpoint
CREATE INDEX "kb_document_multimodal_embedding_hnsw_idx" ON "knowledge_base_documents" USING hnsw ("multimodal_embedding" vector_cosine_ops);--> statement-breakpoint
CREATE INDEX "kb_document_hyde_embedding_hnsw_idx" ON "knowledge_base_documents" USING hnsw ("hyde_embedding" vector_cosine_ops);--> statement-breakpoint
CREATE INDEX "kb_document_source_type_idx" ON "knowledge_base_documents" USING btree ("source_id","chunk_type");--> statement-breakpoint
CREATE INDEX "kb_document_metadata_gin_idx" ON "knowledge_base_documents" USING gin ("metadata");--> statement-breakpoint
CREATE INDEX "kb_source_name_idx" ON "knowledge_base_sources" USING btree ("name");--> statement-breakpoint
CREATE INDEX "kb_source_type_idx" ON "knowledge_base_sources" USING btree ("type");--> statement-breakpoint
CREATE INDEX "kb_source_user_id_idx" ON "knowledge_base_sources" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "knowledge_chunks_file_id_idx" ON "knowledge_chunks" USING btree ("file_id");--> statement-breakpoint
CREATE INDEX "knowledge_files_team_id_idx" ON "knowledge_files" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "knowledge_files_source_id_idx" ON "knowledge_files" USING btree ("source_id");--> statement-breakpoint
CREATE INDEX "knowledge_files_status_idx" ON "knowledge_files" USING btree ("status");--> statement-breakpoint
CREATE INDEX "knowledge_files_openai_file_idx" ON "knowledge_files" USING btree ("team_id","openai_file_id");--> statement-breakpoint
CREATE INDEX "knowledge_sources_team_id_idx" ON "knowledge_sources" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "knowledge_sources_type_idx" ON "knowledge_sources" USING btree ("type");--> statement-breakpoint
CREATE INDEX "knowledge_sources_status_idx" ON "knowledge_sources" USING btree ("status");--> statement-breakpoint
CREATE INDEX "lead_interactions_lead_id_idx" ON "lead_interactions" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "lead_interactions_type_idx" ON "lead_interactions" USING btree ("interaction_type");--> statement-breakpoint
CREATE INDEX "lead_interactions_source_idx" ON "lead_interactions" USING btree ("source");--> statement-breakpoint
CREATE INDEX "lead_interactions_user_id_idx" ON "lead_interactions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "lead_interactions_created_at_idx" ON "lead_interactions" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "lead_notes_team_id_idx" ON "lead_notes" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "lead_notes_lead_id_idx" ON "lead_notes" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "lead_notes_created_by_idx" ON "lead_notes" USING btree ("created_by_user_id");--> statement-breakpoint
CREATE INDEX "lead_name_idx" ON "leads" USING btree ("name");--> statement-breakpoint
CREATE INDEX "lead_email_idx" ON "leads" USING btree ("email");--> statement-breakpoint
CREATE INDEX "lead_status_idx" ON "leads" USING btree ("status");--> statement-breakpoint
CREATE INDEX "lead_deal_stage_idx" ON "leads" USING btree ("deal_stage");--> statement-breakpoint
CREATE INDEX "lead_team_id_idx" ON "leads" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "lead_created_by_idx" ON "leads" USING btree ("created_by_user_id");--> statement-breakpoint
CREATE INDEX "lead_assigned_user_idx" ON "leads" USING btree ("assigned_user_id");--> statement-breakpoint
CREATE INDEX "lead_user_id_idx" ON "leads" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "sessions_user_id_idx" ON "sessions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "sessions_expires_at_idx" ON "sessions" USING btree ("expires_at");--> statement-breakpoint
CREATE INDEX "tasks_lead_id_idx" ON "tasks" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "tasks_status_idx" ON "tasks" USING btree ("status");--> statement-breakpoint
CREATE INDEX "tasks_priority_idx" ON "tasks" USING btree ("priority");--> statement-breakpoint
CREATE INDEX "tasks_assigned_to_idx" ON "tasks" USING btree ("assigned_to");--> statement-breakpoint
CREATE INDEX "tasks_due_date_idx" ON "tasks" USING btree ("due_date");--> statement-breakpoint
CREATE INDEX "tasks_user_id_idx" ON "tasks" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "tasks_created_at_idx" ON "tasks" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "team_integrations_team_id_idx" ON "team_integrations" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "team_integrations_provider_idx" ON "team_integrations" USING btree ("provider");--> statement-breakpoint
CREATE INDEX "team_members_team_id_idx" ON "team_members" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "team_members_user_id_idx" ON "team_members" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "team_phone_numbers_team_id_idx" ON "team_phone_numbers" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "team_phone_numbers_provider_idx" ON "team_phone_numbers" USING btree ("provider");--> statement-breakpoint
CREATE INDEX "team_phone_numbers_number_idx" ON "team_phone_numbers" USING btree ("phone_number");--> statement-breakpoint
CREATE INDEX "team_phone_numbers_status_idx" ON "team_phone_numbers" USING btree ("status");--> statement-breakpoint
CREATE INDEX "team_phone_numbers_agent_idx" ON "team_phone_numbers" USING btree ("assigned_agent_id");--> statement-breakpoint
CREATE INDEX "team_phone_numbers_user_id_idx" ON "team_phone_numbers" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "teams_slug_idx" ON "teams" USING btree ("slug");--> statement-breakpoint
CREATE INDEX "teams_created_by_idx" ON "teams" USING btree ("created_by_user_id");--> statement-breakpoint
CREATE INDEX "telephony_calls_team_id_idx" ON "telephony_calls" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "telephony_calls_call_id_idx" ON "telephony_calls" USING btree ("call_id");--> statement-breakpoint
CREATE INDEX "telephony_calls_queue_entry_id_idx" ON "telephony_calls" USING btree ("queue_entry_id");--> statement-breakpoint
CREATE INDEX "telephony_calls_provider_idx" ON "telephony_calls" USING btree ("provider");--> statement-breakpoint
CREATE INDEX "telephony_calls_status_idx" ON "telephony_calls" USING btree ("status");--> statement-breakpoint
CREATE INDEX "telephony_calls_user_id_idx" ON "telephony_calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "telephony_calls_provider_call_id_idx" ON "telephony_calls" USING btree ("provider","provider_call_id");--> statement-breakpoint
CREATE INDEX "telephony_events_team_id_idx" ON "telephony_events" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "telephony_events_call_id_idx" ON "telephony_events" USING btree ("telephony_call_id");--> statement-breakpoint
CREATE INDEX "telephony_events_provider_idx" ON "telephony_events" USING btree ("provider");--> statement-breakpoint
CREATE INDEX "telephony_events_event_type_idx" ON "telephony_events" USING btree ("event_type");--> statement-breakpoint
CREATE INDEX "telephony_events_received_at_idx" ON "telephony_events" USING btree ("received_at");--> statement-breakpoint
CREATE INDEX "telephony_events_processing_status_idx" ON "telephony_events" USING btree ("processing_status");--> statement-breakpoint
CREATE INDEX "text_lead_id_idx" ON "text_messages" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "text_sent_at_idx" ON "text_messages" USING btree ("sent_at");--> statement-breakpoint
CREATE INDEX "text_user_id_idx" ON "text_messages" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "tool_calls_tool_call_id_idx" ON "tool_calls" USING btree ("tool_call_id");--> statement-breakpoint
CREATE INDEX "tool_calls_call_id_idx" ON "tool_calls" USING btree ("call_id");--> statement-breakpoint
CREATE INDEX "tool_calls_tool_name_idx" ON "tool_calls" USING btree ("tool_name");--> statement-breakpoint
CREATE INDEX "tool_calls_user_id_idx" ON "tool_calls" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "tool_calls_created_at_idx" ON "tool_calls" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "users_email_idx" ON "users" USING btree ("email");--> statement-breakpoint
CREATE INDEX "users_default_team_idx" ON "users" USING btree ("default_team_id");--> statement-breakpoint
CREATE INDEX "visual_element_document_id_idx" ON "visual_elements" USING btree ("document_id");--> statement-breakpoint
CREATE INDEX "visual_element_type_idx" ON "visual_elements" USING btree ("element_type");--> statement-breakpoint
CREATE INDEX "visual_element_user_id_idx" ON "visual_elements" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "visual_element_embedding_hnsw_idx" ON "visual_elements" USING hnsw ("embedding" vector_cosine_ops);--> statement-breakpoint
CREATE INDEX "voice_function_agent_id_idx" ON "voice_agent_functions" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "voice_function_name_idx" ON "voice_agent_functions" USING btree ("name");--> statement-breakpoint
CREATE INDEX "voice_function_user_id_idx" ON "voice_agent_functions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "voice_agent_name_idx" ON "voice_agents" USING btree ("name");--> statement-breakpoint
CREATE INDEX "voice_agent_status_idx" ON "voice_agents" USING btree ("status");--> statement-breakpoint
CREATE INDEX "voice_agent_voice_preset_idx" ON "voice_agents" USING btree ("voice_preset_id");--> statement-breakpoint
CREATE INDEX "voice_agent_role_idx" ON "voice_agents" USING btree ("agent_role_id");--> statement-breakpoint
CREATE INDEX "voice_agent_team_id_idx" ON "voice_agents" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "voice_agent_created_by_idx" ON "voice_agents" USING btree ("created_by_user_id");--> statement-breakpoint
CREATE INDEX "voice_agent_user_id_idx" ON "voice_agents" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "voice_preset_codename_idx" ON "voice_presets" USING btree ("codename");--> statement-breakpoint
CREATE INDEX "voice_preset_language_idx" ON "voice_presets" USING btree ("language");--> statement-breakpoint
CREATE INDEX "voice_preset_gender_idx" ON "voice_presets" USING btree ("gender");--> statement-breakpoint
CREATE INDEX "voice_preset_is_default_idx" ON "voice_presets" USING btree ("is_default");--> statement-breakpoint
CREATE INDEX "voice_preset_sort_order_idx" ON "voice_presets" USING btree ("sort_order");--> statement-breakpoint
CREATE INDEX "voice_recording_session_id_idx" ON "voice_recordings" USING btree ("session_id");--> statement-breakpoint
CREATE INDEX "voice_recording_status_idx" ON "voice_recordings" USING btree ("processing_status");--> statement-breakpoint
CREATE INDEX "voice_recording_user_id_idx" ON "voice_recordings" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "voice_session_session_id_idx" ON "voice_sessions" USING btree ("session_id");--> statement-breakpoint
CREATE INDEX "voice_session_agent_id_idx" ON "voice_sessions" USING btree ("agent_id");--> statement-breakpoint
CREATE INDEX "voice_session_lead_id_idx" ON "voice_sessions" USING btree ("lead_id");--> statement-breakpoint
CREATE INDEX "voice_session_start_time_idx" ON "voice_sessions" USING btree ("start_time");--> statement-breakpoint
CREATE INDEX "voice_session_status_idx" ON "voice_sessions" USING btree ("status");--> statement-breakpoint
CREATE INDEX "voice_session_user_id_idx" ON "voice_sessions" USING btree ("user_id");