-- Apex B2B Solutions - Complete Database Schema
-- PostgreSQL 14+

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- LEADS TABLE - Core lead data
-- ============================================================================
CREATE TABLE leads (
    lead_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source VARCHAR(100) NOT NULL,
    
    -- Contact Information
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(50),
    job_title VARCHAR(200),
    linkedin_url TEXT,
    
    -- Company Information
    company_name VARCHAR(255),
    company_domain VARCHAR(255),
    website TEXT,
    industry VARCHAR(100),
    company_size VARCHAR(50),
    company_revenue VARCHAR(50),
    location VARCHAR(255),
    
    -- Qualification Data
    qualification_score INTEGER DEFAULT 0,
    qualification_status VARCHAR(50) DEFAULT 'pending',
    qualification_criteria JSONB,
    disqualification_reason TEXT,
    
    -- Enrichment Data
    enrichment_data JSONB,
    technologies JSONB,
    funding_data JSONB,
    
    -- Engagement Tracking
    outreach_sent INTEGER DEFAULT 0,
    emails_opened INTEGER DEFAULT 0,
    emails_clicked INTEGER DEFAULT 0,
    replies INTEGER DEFAULT 0,
    meetings_booked INTEGER DEFAULT 0,
    last_interaction TIMESTAMP,
    
    -- AI Insights
    ai_insights JSONB,
    buying_intent VARCHAR(50),
    pain_points JSONB,
    sentiment VARCHAR(50),
    next_best_action TEXT,
    
    -- Metadata
    message TEXT,
    utm_source VARCHAR(100),
    utm_campaign VARCHAR(100),
    utm_medium VARCHAR(100),
    utm_content VARCHAR(100),
    
    -- Timestamps
    captured_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    
    -- Status
    status VARCHAR(50) DEFAULT 'new',
    
    -- Constraints
    CONSTRAINT valid_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Indexes for leads table
CREATE INDEX idx_leads_email ON leads(email);
CREATE INDEX idx_leads_company_domain ON leads(company_domain);
CREATE INDEX idx_leads_status ON leads(status);
CREATE INDEX idx_leads_qualification_status ON leads(qualification_status);
CREATE INDEX idx_leads_captured_at ON leads(captured_at);
CREATE INDEX idx_leads_source ON leads(source);
CREATE INDEX idx_leads_buying_intent ON leads(buying_intent);

-- ============================================================================
-- INTERACTIONS TABLE - All communication logs
-- ============================================================================
CREATE TABLE interactions (
    interaction_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lead_id UUID REFERENCES leads(lead_id) ON DELETE CASCADE,
    interaction_type VARCHAR(50) NOT NULL, -- 'outreach', 'follow_up', 'reply', 'meeting', 'nurture'
    channel VARCHAR(50) NOT NULL, -- 'email', 'linkedin', 'phone', 'chat'
    direction VARCHAR(20) NOT NULL, -- 'outbound', 'inbound'
    subject TEXT,
    message TEXT,
    sent_at TIMESTAMP,
    opened_at TIMESTAMP,
    clicked_at TIMESTAMP,
    replied_at TIMESTAMP,
    status VARCHAR(50) DEFAULT 'sent', -- 'sent', 'delivered', 'opened', 'clicked', 'replied', 'bounced'
    metadata JSONB,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for interactions table
CREATE INDEX idx_interactions_lead_id ON interactions(lead_id);
CREATE INDEX idx_interactions_sent_at ON interactions(sent_at);
CREATE INDEX idx_interactions_status ON interactions(status);
CREATE INDEX idx_interactions_type ON interactions(interaction_type);

-- ============================================================================
-- NURTURE QUEUE TABLE - Nurture campaign management
-- ============================================================================
CREATE TABLE nurture_queue (
    queue_id SERIAL PRIMARY KEY,
    lead_id UUID REFERENCES leads(lead_id) ON DELETE CASCADE,
    queue_type VARCHAR(50) NOT NULL, -- 'unqualified', 'no_reply', 'timing', 'budget', 'educational'
    nurture_stage VARCHAR(50) DEFAULT 'awareness', -- 'awareness', 'consideration', 'decision'
    priority INTEGER DEFAULT 5,
    last_contact TIMESTAMP,
    scheduled_for TIMESTAMP NOT NULL,
    touches_count INTEGER DEFAULT 0,
    engagement_score INTEGER DEFAULT 0,
    status VARCHAR(50) DEFAULT 'active', -- 'active', 'paused', 'completed', 'requalified', 'unsubscribed'
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for nurture_queue table
CREATE INDEX idx_nurture_queue_scheduled ON nurture_queue(scheduled_for);
CREATE INDEX idx_nurture_queue_status ON nurture_queue(status);
CREATE INDEX idx_nurture_queue_lead_id ON nurture_queue(lead_id);
CREATE INDEX idx_nurture_queue_type ON nurture_queue(queue_type);

-- ============================================================================
-- FOLLOW_UP_QUEUE TABLE - Scheduled follow-ups
-- ============================================================================
CREATE TABLE follow_up_queue (
    followup_id SERIAL PRIMARY KEY,
    lead_id UUID REFERENCES leads(lead_id) ON DELETE CASCADE,
    sequence_step INTEGER NOT NULL,
    scheduled_for TIMESTAMP NOT NULL,
    template_name VARCHAR(100),
    status VARCHAR(50) DEFAULT 'scheduled', -- 'scheduled', 'sent', 'cancelled', 'failed'
    sent_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for follow_up_queue table
CREATE INDEX idx_followup_scheduled ON follow_up_queue(scheduled_for);
CREATE INDEX idx_followup_status ON follow_up_queue(status);
CREATE INDEX idx_followup_lead_id ON follow_up_queue(lead_id);

-- ============================================================================
-- EMAIL_TEMPLATES TABLE - Email template library
-- ============================================================================
CREATE TABLE email_templates (
    template_id SERIAL PRIMARY KEY,
    template_name VARCHAR(100) UNIQUE NOT NULL,
    template_type VARCHAR(50) NOT NULL, -- 'outreach', 'follow_up', 'nurture'
    subject_template TEXT NOT NULL,
    body_template TEXT NOT NULL,
    variables JSONB,
    is_active BOOLEAN DEFAULT true,
    performance_metrics JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Index for email_templates table
CREATE INDEX idx_templates_name ON email_templates(template_name);
CREATE INDEX idx_templates_type ON email_templates(template_type);
CREATE INDEX idx_templates_active ON email_templates(is_active);

-- ============================================================================
-- CONTENT_LIBRARY TABLE - Marketing content for nurture
-- ============================================================================
CREATE TABLE content_library (
    content_id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    content_type VARCHAR(50) NOT NULL, -- 'blog_post', 'case_study', 'webinar', 'whitepaper', 'ebook'
    url TEXT NOT NULL,
    target_industry VARCHAR(100),
    target_stage VARCHAR(50), -- 'awareness', 'consideration', 'decision'
    target_persona VARCHAR(100),
    topics JSONB,
    performance_score INTEGER DEFAULT 50,
    views INTEGER DEFAULT 0,
    downloads INTEGER DEFAULT 0,
    conversions INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for content_library table
CREATE INDEX idx_content_type ON content_library(content_type);
CREATE INDEX idx_content_industry ON content_library(target_industry);
CREATE INDEX idx_content_performance ON content_library(performance_score);
CREATE INDEX idx_content_stage ON content_library(target_stage);

-- ============================================================================
-- CONVERSATION_ANALYSIS TABLE - AI conversation insights
-- ============================================================================
CREATE TABLE conversation_analysis (
    analysis_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lead_id UUID REFERENCES leads(lead_id) ON DELETE CASCADE,
    interaction_id UUID REFERENCES interactions(interaction_id) ON DELETE CASCADE,
    sentiment VARCHAR(50), -- 'positive', 'neutral', 'negative'
    intent VARCHAR(50), -- 'high', 'medium', 'low', 'objection'
    pain_points JSONB,
    objections JSONB,
    timeline_signals TEXT,
    budget_signals TEXT,
    competitors_mentioned JSONB,
    decision_makers JSONB,
    next_best_action TEXT,
    summary TEXT,
    analyzed_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for conversation_analysis table
CREATE INDEX idx_conversation_lead ON conversation_analysis(lead_id);
CREATE INDEX idx_conversation_sentiment ON conversation_analysis(sentiment);
CREATE INDEX idx_conversation_intent ON conversation_analysis(intent);
CREATE INDEX idx_conversation_interaction ON conversation_analysis(interaction_id);

-- ============================================================================
-- API_USAGE_LOG TABLE - Track API calls and costs
-- ============================================================================
CREATE TABLE api_usage_log (
    id SERIAL PRIMARY KEY,
    api_name VARCHAR(50) NOT NULL,
    endpoint VARCHAR(255),
    lead_id UUID REFERENCES leads(lead_id) ON DELETE SET NULL,
    status_code INTEGER,
    response_time_ms INTEGER,
    cost_cents DECIMAL(10,2),
    error_message TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for api_usage_log table
CREATE INDEX idx_api_usage_name ON api_usage_log(api_name);
CREATE INDEX idx_api_usage_created ON api_usage_log(created_at);
CREATE INDEX idx_api_usage_lead ON api_usage_log(lead_id);

-- ============================================================================
-- ERROR_LOG TABLE - System error tracking
-- ============================================================================
CREATE TABLE error_log (
    error_id SERIAL PRIMARY KEY,
    workflow_name VARCHAR(100),
    error_type VARCHAR(100),
    error_message TEXT,
    error_stack TEXT,
    lead_id UUID REFERENCES leads(lead_id) ON DELETE SET NULL,
    input_data JSONB,
    severity VARCHAR(20) DEFAULT 'error', -- 'warning', 'error', 'critical'
    resolved BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for error_log table
CREATE INDEX idx_error_workflow ON error_log(workflow_name);
CREATE INDEX idx_error_severity ON error_log(severity);
CREATE INDEX idx_error_created ON error_log(created_at);
CREATE INDEX idx_error_resolved ON error_log(resolved);

-- ============================================================================
-- TRIGGERS - Automatic timestamp updates
-- ============================================================================

-- Update timestamp trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to tables with updated_at column
CREATE TRIGGER update_leads_updated_at
    BEFORE UPDATE ON leads
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_nurture_queue_updated_at
    BEFORE UPDATE ON nurture_queue
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_email_templates_updated_at
    BEFORE UPDATE ON email_templates
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_content_library_updated_at
    BEFORE UPDATE ON content_library
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- CONTENT PERFORMANCE TRACKING TRIGGER
-- ============================================================================

CREATE OR REPLACE FUNCTION update_content_performance()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.clicked_at IS NOT NULL AND OLD.clicked_at IS NULL THEN
        UPDATE content_library
        SET views = views + 1,
            performance_score = LEAST(100, performance_score + 1)
        WHERE content_id = (NEW.metadata->>'content_id')::integer;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER track_content_engagement
    AFTER UPDATE ON interactions
    FOR EACH ROW
    WHEN (NEW.clicked_at IS NOT NULL AND OLD.clicked_at IS NULL)
    EXECUTE FUNCTION update_content_performance();

-- ============================================================================
-- MATERIALIZED VIEWS - For reporting performance
-- ============================================================================

-- Daily funnel metrics view
CREATE MATERIALIZED VIEW daily_funnel_metrics AS
SELECT 
    DATE(captured_at) as date,
    source,
    COUNT(*) as total_leads,
    COUNT(CASE WHEN qualification_status = 'qualified' THEN 1 END) as qualified_leads,
    COUNT(CASE WHEN status = 'researched' THEN 1 END) as researched_leads,
    COUNT(CASE WHEN outreach_sent > 0 THEN 1 END) as outreach_sent,
    COUNT(CASE WHEN replies > 0 THEN 1 END) as replies_received,
    COUNT(CASE WHEN meetings_booked > 0 THEN 1 END) as meetings_booked,
    ROUND(AVG(qualification_score), 2) as avg_qualification_score
FROM leads
GROUP BY DATE(captured_at), source;

CREATE INDEX idx_daily_funnel_date ON daily_funnel_metrics(date);
CREATE INDEX idx_daily_funnel_source ON daily_funnel_metrics(source);

-- Weekly performance summary view
CREATE MATERIALIZED VIEW weekly_performance_summary AS
SELECT 
    DATE_TRUNC('week', captured_at) as week_start,
    COUNT(*) as total_leads,
    COUNT(CASE WHEN qualification_status = 'qualified' THEN 1 END) as qualified,
    ROUND(COUNT(CASE WHEN qualification_status = 'qualified' THEN 1 END) * 100.0 / COUNT(*), 2) as qualification_rate,
    COUNT(CASE WHEN outreach_sent > 0 THEN 1 END) as outreach_sent,
    COUNT(CASE WHEN replies > 0 THEN 1 END) as replies,
    ROUND(COUNT(CASE WHEN replies > 0 THEN 1 END) * 100.0 / NULLIF(COUNT(CASE WHEN outreach_sent > 0 THEN 1 END), 0), 2) as response_rate
FROM leads
GROUP BY DATE_TRUNC('week', captured_at);

CREATE INDEX idx_weekly_performance_week ON weekly_performance_summary(week_start);

-- ============================================================================
-- SAMPLE DATA - Email Templates
-- ============================================================================

INSERT INTO email_templates (template_name, template_type, subject_template, body_template, variables) VALUES
('high_intent', 'outreach', 'Quick chat about {{pain_point}}?', 
'Hi {{first_name}},

I saw you''re the {{job_title}} at {{company_name}} and noticed {{trigger}}.

Many {{job_title}}s we work with struggle with {{pain_point}}. We''ve helped companies like {{similar_company}} {{specific_result}}.

Would you be open to a 15-minute call next week to explore if we could help {{company_name}} achieve similar results?

Best,
{{sender_name}}',
'["first_name", "job_title", "company_name", "trigger", "pain_point", "similar_company", "specific_result", "sender_name"]'),

('pain_point', 'outreach', '{{pain_point}} at {{company_name}}?',
'Hi {{first_name}},

Most {{job_title}}s at {{company_size}} companies tell us that {{pain_point}} is one of their biggest challenges.

We''ve developed a solution that''s helped companies like {{similar_company}} {{specific_metric_improvement}}.

Would you be interested in seeing how this might work for {{company_name}}?

Best,
{{sender_name}}',
'["first_name", "job_title", "company_size", "pain_point", "similar_company", "specific_metric_improvement", "company_name", "sender_name"]'),

('follow_up_1', 'follow_up', 'Re: {{original_subject}}',
'Hi {{first_name}},

I wanted to follow up on my email from earlier this week about {{topic}}.

I know you''re busy, so I''ll keep this brief: {{one_sentence_value_prop}}.

Would a 10-minute call next Tuesday or Wednesday work for you?

Best,
{{sender_name}}',
'["first_name", "original_subject", "topic", "one_sentence_value_prop", "sender_name"]'),

('educational_basics', 'nurture', 'Quick resource for {{job_title}}s',
'Hi {{first_name}},

I know we reached out before, but I wanted to share something that might be helpful regardless of whether we work together.

We just published a guide on {{topic}}. It covers:
- {{key_point_1}}
- {{key_point_2}}
- {{key_point_3}}

No forms, no gates - just helpful content: {{content_url}}

Hope it''s useful!

Best,
{{sender_name}}',
'["first_name", "job_title", "topic", "key_point_1", "key_point_2", "key_point_3", "content_url", "sender_name"]');

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Function to refresh all materialized views
CREATE OR REPLACE FUNCTION refresh_all_materialized_views()
RETURNS void AS $$
BEGIN
    REFRESH MATERIALIZED VIEW daily_funnel_metrics;
    REFRESH MATERIALIZED VIEW weekly_performance_summary;
END;
$$ LANGUAGE plpgsql;

-- Function to clean old data
CREATE OR REPLACE FUNCTION cleanup_old_data()
RETURNS void AS $$
BEGIN
    -- Delete error logs older than 90 days
    DELETE FROM error_log WHERE created_at < NOW() - INTERVAL '90 days';
    
    -- Delete API usage logs older than 1 year
    DELETE FROM api_usage_log WHERE created_at < NOW() - INTERVAL '1 year';
    
    -- Archive old interactions (optional - comment out if you want to keep all)
    -- DELETE FROM interactions WHERE created_at < NOW() - INTERVAL '2 years';
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- GRANTS - Set appropriate permissions
-- ============================================================================

-- Create application user (replace 'apex_app' with your application username)
-- CREATE USER apex_app WITH PASSWORD 'your_secure_password';

-- Grant permissions
-- GRANT CONNECT ON DATABASE apex_b2b TO apex_app;
-- GRANT USAGE ON SCHEMA public TO apex_app;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO apex_app;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO apex_app;

-- ============================================================================
-- COMMENTS - Documentation
-- ============================================================================

COMMENT ON TABLE leads IS 'Core table storing all lead information and tracking';
COMMENT ON TABLE interactions IS 'Log of all communications with leads';
COMMENT ON TABLE nurture_queue IS 'Queue for managing nurture campaigns';
COMMENT ON TABLE email_templates IS 'Library of email templates for outreach and nurture';
COMMENT ON TABLE content_library IS 'Marketing content used in nurture campaigns';
COMMENT ON TABLE conversation_analysis IS 'AI-powered analysis of conversations';
COMMENT ON TABLE api_usage_log IS 'Tracking of external API calls and costs';
COMMENT ON TABLE error_log IS 'System error tracking and debugging';

-- ============================================================================
-- COMPLETION MESSAGE
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE 'Apex B2B Solutions database schema created successfully!';
    RAISE NOTICE 'Next steps:';
    RAISE NOTICE '1. Review and adjust user permissions';
    RAISE NOTICE '2. Set up scheduled job to refresh materialized views daily';
    RAISE NOTICE '3. Set up scheduled job to run cleanup_old_data() monthly';
    RAISE NOTICE '4. Configure backup strategy';
END $$;
