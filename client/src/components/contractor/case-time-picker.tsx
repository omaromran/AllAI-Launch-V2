import { useState, useEffect } from "react";
import { useQuery, useMutation } from "@tanstack/react-query";
import { useToast } from "@/hooks/use-toast";
import { apiRequest, queryClient } from "@/lib/queryClient";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Calendar } from "@/components/ui/calendar";
import { AlertCircle, Calendar as CalendarIcon, Clock, CheckCircle2, AlertTriangle } from "lucide-react";
import { format, addMinutes, parseISO, isSameDay, startOfDay } from "date-fns";
import { Textarea } from "@/components/ui/textarea";
import { DayContentProps } from "react-day-picker";

const TIME_OPTIONS = Array.from({ length: 48 }, (_, i) => {
  const hour = Math.floor(i / 2);
  const minute = i % 2 === 0 ? "00" : "30";
  const time = `${hour.toString().padStart(2, "0")}:${minute}`;
  const displayHour = hour === 0 ? 12 : hour > 12 ? hour - 12 : hour;
  const ampm = hour < 12 ? "AM" : "PM";
  return {
    value: time,
    label: `${displayHour}:${minute} ${ampm}`,
  };
});

interface ScheduledSlot {
  startTime: string;
  endTime: string;
  durationMinutes: number;
  notes: string;
}

interface CaseTimePickerProps {
  caseId: string;
  contractorId: string;
  estimatedDurationMinutes?: number;
  priority?: string;
  onScheduled?: (slot: ScheduledSlot) => void;
}

interface SmartSuggestion {
  suggestedStartTime: string;
  suggestedEndTime: string;
  durationMinutes: number;
  urgencyReason: string;
  priority: string;
}

interface ConflictCheck {
  hasConflict: boolean;
  conflicts: {
    appointments: any[];
    cases: any[];
  };
}

export default function CaseTimePicker({
  caseId,
  contractorId,
  estimatedDurationMinutes = 120,
  priority = "Medium",
  onScheduled
}: CaseTimePickerProps) {
  const { toast } = useToast();
  const [selectedDate, setSelectedDate] = useState<Date | undefined>(new Date());
  const [selectedTime, setSelectedTime] = useState<string>("09:00");
  const [durationHours, setDurationHours] = useState(estimatedDurationMinutes / 60);
  const [notes, setNotes] = useState("");
  const [conflictCheck, setConflictCheck] = useState<ConflictCheck | null>(null);
  
  // Convert hours to minutes for calculations
  const durationMinutes = Math.round(durationHours * 60);
  
  console.log("🎯 CaseTimePicker contractor ID:", contractorId);

  // Fetch smart time suggestions
  const { data: suggestion, isLoading: suggestionLoading } = useQuery<SmartSuggestion | null>({
    queryKey: ["/api/cases", caseId, "suggest-times", contractorId],
    queryFn: async () => {
      console.log("🔮 Fetching AI suggestions for contractor:", contractorId);
      if (!contractorId) return null;
      const result = await apiRequest("POST", `/api/cases/${caseId}/suggest-times`, {
        contractorId,
        durationMinutes: estimatedDurationMinutes
      }) as unknown as SmartSuggestion;
      return result;
    },
    enabled: !!contractorId
  });

  // Fetch contractor's appointments
  const { data: appointments = [], isLoading: appointmentsLoading, error: appointmentsError } = useQuery<any[]>({
    queryKey: ["/api/contractors", contractorId, "appointments"],
    queryFn: async () => {
      console.log("📅 Fetching appointments for contractor:", contractorId);
      const result = await apiRequest("GET", `/api/contractors/${contractorId}/appointments`);
      console.log("✅ Got appointments:", Array.isArray(result) ? result.length : 0, "items");
      return Array.isArray(result) ? result : [];
    },
    enabled: !!contractorId
  });
  
  console.log("📊 CaseTimePicker state - contractorId:", contractorId, "appointments:", appointments.length, "loading:", appointmentsLoading, "error:", appointmentsError);

  // Set suggested time as default
  useEffect(() => {
    if (suggestion && suggestion.suggestedStartTime) {
      const suggestedDate = parseISO(suggestion.suggestedStartTime);
      setSelectedDate(suggestedDate);
      setSelectedTime(format(suggestedDate, "HH:mm"));
      setDurationHours(suggestion.durationMinutes / 60);
    }
  }, [suggestion]);

  // Check for conflicts and update parent whenever date/time changes
  useEffect(() => {
    if (!selectedDate || !selectedTime) return;

    const checkConflicts = async () => {
      const [hours, minutes] = selectedTime.split(":").map(Number);
      const startDateTime = new Date(selectedDate);
      startDateTime.setHours(hours, minutes, 0, 0);
      
      const endDateTime = addMinutes(startDateTime, durationMinutes);

      try {
        const result = await apiRequest("POST", `/api/contractors/${contractorId}/check-conflicts`, {
          startTime: startDateTime.toISOString(),
          endTime: endDateTime.toISOString()
        }) as unknown as ConflictCheck;
        setConflictCheck(result);
        
        // Automatically notify parent of the selected time slot (ONLY if no conflict)
        if (onScheduled) {
          if (!result.hasConflict) {
            onScheduled({
              startTime: startDateTime.toISOString(),
              endTime: endDateTime.toISOString(),
              durationMinutes,
              notes
            });
          } else {
            // Clear the parent's slot when there's a conflict
            onScheduled({
              startTime: "",
              endTime: "",
              durationMinutes: 0,
              notes: ""
            });
          }
        }
      } catch (error) {
        console.error("Error checking conflicts:", error);
        // On error, also clear the slot to be safe
        if (onScheduled) {
          onScheduled({
            startTime: "",
            endTime: "",
            durationMinutes: 0,
            notes: ""
          });
        }
      }
    };

    checkConflicts();
  }, [selectedDate, selectedTime, durationMinutes, contractorId, notes, onScheduled]);

  const calculateEndTime = () => {
    if (!selectedDate || !selectedTime) return "";
    const [hours, minutes] = selectedTime.split(":").map(Number);
    const startDateTime = new Date(selectedDate);
    startDateTime.setHours(hours, minutes, 0, 0);
    const endDateTime = addMinutes(startDateTime, durationMinutes);
    return format(endDateTime, "h:mm a");
  };

  // Get appointments for selected day
  const dayAppointments = selectedDate 
    ? appointments.filter((apt: any) => {
        const aptDate = parseISO(apt.scheduledStartAt);
        return isSameDay(aptDate, selectedDate);
      })
    : [];

  // Get all days with appointments for visual indicators
  const daysWithAppointments = new Set(
    appointments.map((apt: any) => {
      const aptDate = parseISO(apt.scheduledStartAt);
      return format(aptDate, 'yyyy-MM-dd');
    })
  );

  // Custom day content to show indicators
  const renderDay = (day: Date) => {
    const dateKey = format(day, 'yyyy-MM-dd');
    const hasAppointments = daysWithAppointments.has(dateKey);
    
    return (
      <div className="relative w-full h-full flex items-center justify-center">
        <span>{format(day, 'd')}</span>
        {hasAppointments && (
          <div className="absolute bottom-1 left-1/2 transform -translate-x-1/2 flex gap-0.5">
            <div className="w-1 h-1 rounded-full bg-blue-500"></div>
          </div>
        )}
      </div>
    );
  };

  const handleSubmit = () => {
    if (!selectedDate || !selectedTime) {
      toast({
        title: "Missing Information",
        description: "Please select both date and time",
        variant: "destructive"
      });
      return;
    }

    if (conflictCheck?.hasConflict) {
      toast({
        title: "Time Conflict",
        description: "The selected time conflicts with an existing appointment. Please choose a different time.",
        variant: "destructive"
      });
      return;
    }

    const [hours, minutes] = selectedTime.split(":").map(Number);
    const startDateTime = new Date(selectedDate);
    startDateTime.setHours(hours, minutes, 0, 0);
    const endDateTime = addMinutes(startDateTime, durationMinutes);

    // Pass the selected slot back to parent
    if (onScheduled) {
      onScheduled({
        startTime: startDateTime.toISOString(),
        endTime: endDateTime.toISOString(),
        durationMinutes,
        notes
      });
    }
  };

  return (
    <div className="space-y-6" data-testid="case-time-picker">
      {/* Smart Suggestion Banner */}
      {suggestion && suggestion.suggestedStartTime && (
        <Card className="border-blue-200 dark:border-blue-800 bg-blue-50 dark:bg-blue-950">
          <CardHeader className="pb-3">
            <CardTitle className="text-sm font-medium flex items-center gap-2">
              <Clock className="h-4 w-4" />
              AI Suggested Time
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-2">
            <div className="text-sm">
              <strong>When:</strong> {format(parseISO(suggestion.suggestedStartTime), "EEE, MMM d 'at' h:mm a")}
            </div>
            <div className="text-sm">
              <strong>Duration:</strong> {suggestion.durationMinutes} minutes ({Math.floor(suggestion.durationMinutes / 60)}h {suggestion.durationMinutes % 60}m)
            </div>
            <div className="text-xs text-muted-foreground">{suggestion.urgencyReason}</div>
          </CardContent>
        </Card>
      )}

      <div className="grid md:grid-cols-2 gap-6">
        {/* Date Picker */}
        <div className="space-y-4">
          <Label className="flex items-center gap-2">
            <CalendarIcon className="h-4 w-4" />
            Select Date
          </Label>
          <Calendar
            mode="single"
            selected={selectedDate}
            onSelect={setSelectedDate}
            disabled={(date) => date < new Date(new Date().setHours(0, 0, 0, 0))}
            className="rounded-md border"
            data-testid="calendar-date-picker"
            components={{
              DayContent: ({ date }) => renderDay(date)
            }}
          />
        </div>

        {/* Time & Duration Picker */}
        <div className="space-y-4">
          <div>
            <Label htmlFor="time">Start Time</Label>
            <select
              id="time"
              value={selectedTime}
              onChange={(e) => setSelectedTime(e.target.value)}
              className="w-full mt-1 px-3 py-2 border rounded-md bg-background"
              data-testid="select-start-time"
            >
              {TIME_OPTIONS.map((time) => (
                <option key={time.value} value={time.value}>
                  {time.label}
                </option>
              ))}
            </select>
          </div>

          <div>
            <Label htmlFor="duration">Duration (hours)</Label>
            <Input
              id="duration"
              type="number"
              min="0.5"
              step="0.5"
              value={durationHours}
              onChange={(e) => setDurationHours(parseFloat(e.target.value) || 1)}
              data-testid="input-duration"
            />
            <p className="text-xs text-muted-foreground mt-1">
              End time: {calculateEndTime()}
            </p>
          </div>

          <div>
            <Label htmlFor="notes">Scheduling Notes (Optional)</Label>
            <Textarea
              id="notes"
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Add any notes about this appointment..."
              className="mt-1"
              data-testid="textarea-notes"
            />
          </div>

          {/* Conflict Warning */}
          {conflictCheck?.hasConflict && (
            <div className="p-3 rounded-md bg-red-50 dark:bg-red-950 border border-red-200 dark:border-red-800 flex items-start gap-2">
              <AlertTriangle className="h-5 w-5 text-red-600 dark:text-red-400 mt-0.5 flex-shrink-0" />
              <div className="text-sm">
                <strong className="text-red-900 dark:text-red-100">Time Conflict!</strong>
                <p className="text-red-700 dark:text-red-300 mt-1">
                  You have {conflictCheck.conflicts.appointments.length + conflictCheck.conflicts.cases.length} existing appointment(s) at this time.
                </p>
              </div>
            </div>
          )}

          {/* Success Indicator */}
          {conflictCheck && !conflictCheck.hasConflict && selectedDate && selectedTime && (
            <div className="p-3 rounded-md bg-green-50 dark:bg-green-950 border border-green-200 dark:border-green-800 flex items-center gap-2">
              <CheckCircle2 className="h-5 w-5 text-green-600 dark:text-green-400" />
              <span className="text-sm text-green-900 dark:text-green-100">
                This time slot is available
              </span>
            </div>
          )}
        </div>
      </div>

      {/* Existing Appointments for Selected Day */}
      {dayAppointments.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle className="text-sm">
              Your Schedule on {selectedDate && format(selectedDate, "MMM d, yyyy")}
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-2">
              {dayAppointments.map((apt: any) => (
                <div
                  key={apt.id}
                  className="p-2 rounded bg-muted text-sm flex items-center justify-between"
                  data-testid={`appointment-${apt.id}`}
                >
                  <span>
                    {format(parseISO(apt.scheduledStartAt), "h:mm a")} - 
                    {format(parseISO(apt.scheduledEndAt), "h:mm a")}
                  </span>
                  <span className="text-muted-foreground">{apt.status}</span>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      )}
    </div>
  );
}
