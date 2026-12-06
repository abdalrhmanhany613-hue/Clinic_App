import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const CLINIC_SLOTS = [
  "10:00",
  "11:00",
  "14:00",
  "15:00",
  "16:00",
  "17:00",
  "17:30",
  "18:00",
  "18:30",
  "19:00",
  "19:30",
  "20:00",
];

interface DoctorRow {
  id: number;
  name: string;
  specialty: string | null;
  department_id: number | null;
  price: number | null;
  rating: number | null;
}

interface DepartmentRow {
  id: number;
  name: string;
}

interface AppointmentRow {
  doctor_id: number | null;
  appointment_date: string;
  appointment_time: string;
  status: string;
}

function cairoToday(): Date {
  const now = new Date();
  const cairoStr = now.toLocaleString("en-US", { timeZone: "Africa/Cairo" });
  return new Date(cairoStr);
}

function formatDateISO(d: Date): string {
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, "0");
  const day = String(d.getDate()).padStart(2, "0");
  return `${y}-${m}-${day}`;
}

function formatArabicDate(iso: string): string {
  const parts = iso.split("-").map(Number);
  if (parts.length !== 3) return iso;
  const d = new Date(parts[0], parts[1] - 1, parts[2]);
  const wd = [
    "الأحد",
    "الاثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
  ];
  const mo = [
    "يناير",
    "فبراير",
    "مارس",
    "أبريل",
    "مايو",
    "يونيو",
    "يوليو",
    "أغسطس",
    "سبتمبر",
    "أكتوبر",
    "نوفمبر",
    "ديسمبر",
  ];
  return `${wd[d.getDay()]} ${d.getDate()} ${mo[d.getMonth()]}`;
}

function formatTimeAr(hhmm: string): string {
  const m = hhmm.match(/^(\d{1,2}):(\d{2})/);
  if (!m) return hhmm;
  const h = parseInt(m[1], 10);
  const min = m[2];
  const period = h >= 12 ? "م" : "ص";
  const h12 = h % 12 === 0 ? 12 : h % 12;
  return `${String(h12).padStart(2, "0")}:${min} ${period}`;
}

function toMinutes(hhmm: string): number {
  const m = hhmm.match(/^(\d{1,2}):(\d{2})/);
  if (!m) return 0;
  return parseInt(m[1], 10) * 60 + parseInt(m[2], 10);
}

function normalizeArabic(text: string): string {
  return text
    .toLowerCase()
    .replace(/[أإآ]/g, "ا")
    .replace(/ة/g, "ه")
    .replace(/ى/g, "ي")
    .replace(/[\u064B-\u065F]/g, "")
    .trim();
}

function extractDate(norm: string): { iso: string; label: string } {
  const base = cairoToday();
  const isoMatch = norm.match(/\b(\d{4}-\d{2}-\d{2})\b/);
  if (isoMatch) {
    return { iso: isoMatch[1], label: formatArabicDate(isoMatch[1]) };
  }
  if (norm.includes("بعد بكر") || norm.includes("بعد غد")) {
    const d = new Date(base);
    d.setDate(d.getDate() + 2);
    const iso = formatDateISO(d);
    return { iso, label: `بعد بكرة (${formatArabicDate(iso)})` };
  }
  if (norm.includes("بكر") || norm.includes("غد") || norm.includes("tomorrow")) {
    const d = new Date(base);
    d.setDate(d.getDate() + 1);
    const iso = formatDateISO(d);
    return { iso, label: `بكرة (${formatArabicDate(iso)})` };
  }
  const iso = formatDateISO(base);
  return { iso, label: `النهاردة (${formatArabicDate(iso)})` };
}

function extractTime(norm: string): string | null {
  // Match HH:MM
  const hm = norm.match(/\b(\d{1,2}):(\d{2})\b/);
  if (hm) {
    let h = parseInt(hm[1], 10);
    const min = hm[2];
    const isPm =
      norm.includes("مساء") ||
      norm.includes("العصر") ||
      norm.includes("بالليل") ||
      norm.includes("pm") ||
      /\bم\b/.test(norm);
    const isAm =
      norm.includes("صباح") || norm.includes("الصبح") || norm.includes("am");
    if (isPm && h < 12) h += 12;
    else if (!isAm && h >= 1 && h <= 9) h += 12; // clinic afternoon hours
    return `${String(h).padStart(2, "0")}:${min}`;
  }

  // Match "الساعة 5" or "5 العصر" or "5 ونص"
  const hOnly = norm.match(
    /(?:الساع[هة]\s*|ساع[هة]\s*|at\s*)?(\d{1,2})(?:\s*(?:ونص|و\s*نصف))?(?:\s*(?:العصر|مساءً?|بالليل|صباحاً?|الصبح|pm|am|م|ص))?/,
  );
  if (hOnly) {
    const raw = parseInt(hOnly[1], 10);
    // Avoid matching phone numbers or years
    if (raw >= 1 && raw <= 23) {
      let h = raw;
      const hasContext =
        norm.includes("ساع") ||
        norm.includes("العصر") ||
        norm.includes("مساء") ||
        norm.includes("صباح") ||
        norm.includes("بالليل") ||
        norm.includes("ونص") ||
        norm.includes("pm") ||
        norm.includes("am") ||
        /\b\d{1,2}\s*[مص]\b/.test(norm);
      if (!hasContext && raw > 12) return null;
      if (hasContext || (raw >= 1 && raw <= 11)) {
        const isAm =
          norm.includes("صباح") ||
          norm.includes("الصبح") ||
          norm.includes("am") ||
          /\b\d{1,2}\s*ص\b/.test(norm);
        if (!isAm && h >= 1 && h <= 9) h += 12;
        else if (
          (norm.includes("مساء") ||
            norm.includes("العصر") ||
            norm.includes("pm")) &&
          h < 12
        ) {
          h += 12;
        }
        const min = norm.includes("ونص") || norm.includes("نصف") ? "30" : "00";
        return `${String(h).padStart(2, "0")}:${min}`;
      }
    }
  }
  return null;
}

function matchSpecialty(norm: string): string | null {
  const map: Array<[string[], string]> = [
    [["باطن", "internal", "معده", "جهاز هضمي"], "باطنة"],
    [["اسنان", "سنان", "ضرس", "dental", "dentist"], "أسنان"],
    [["عيون", "رمد", "نظر", "eye", "ophthalm"], "عيون"],
    [["قلب", "cardio", "ضغط", "اوعيه"], "قلب"],
  ];
  for (const [keys, spec] of map) {
    if (keys.some((k) => norm.includes(k))) return spec;
  }
  return null;
}

function doctorMatchesSpecialty(doc: DoctorRow, spec: string): boolean {
  const s = normalizeArabic(doc.specialty ?? "");
  if (spec === "قلب") return s.includes("قلب") || s.includes("cardio");
  return s.includes(normalizeArabic(spec));
}

const DOCTOR_ALIASES: Record<number, string[]> = {
  1: ["احمد علي", "ahmed ali", "احمد"],
  2: ["ساره محمد", "sara mohamed", "ساره"],
  3: ["عمر حسن", "omar hassan", "عمر"],
  4: ["نور عادل", "nour adel", "نور"],
};

function findDoctorsByQuery(
  norm: string,
  doctors: DoctorRow[],
): { matched: DoctorRow[]; spec: string | null } {
  const byName = doctors.filter((d) => {
    const cleanName = normalizeArabic(d.name).replace(/^د\.?\s*|^dr\.?\s*/i, "");
    const parts = cleanName.split(/\s+/).filter((p) => p.length >= 3);
    if (parts.some((p) => norm.includes(p))) return true;
    const aliases = DOCTOR_ALIASES[d.id] ?? [];
    return aliases.some((a) => norm.includes(a));
  });
  if (byName.length > 0) {
    return { matched: byName, spec: null };
  }

  const spec = matchSpecialty(norm);
  if (spec) {
    return {
      matched: doctors.filter((d) => doctorMatchesSpecialty(d, spec)),
      spec,
    };
  }

  return { matched: [], spec: null };
}

function isClinicRelated(norm: string): boolean {
  const keywords = [
    "دكتور",
    "طبيب",
    "عياد",
    "مستشف",
    "كشف",
    "حجز",
    "احجز",
    "معاد",
    "مواعيد",
    "تخصص",
    "اقسام",
    "قسم",
    "سعر",
    "اسعار",
    "تقييم",
    "فاضي",
    "متاح",
    "بكر",
    "النهارد",
    "اليوم",
    "قلب",
    "باطن",
    "اسنان",
    "عيون",
    "سنان",
    "doctor",
    "clinic",
    "book",
    "appointment",
    "cardio",
    "slot",
    "price",
    "سلام",
    "اهلا",
    "مرحبا",
    "مساء",
    "صباح",
    "شكرا",
    "hello",
    "hi",
  ];
  return keywords.some((k) => norm.includes(k));
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const message = String(body?.message ?? "").trim();

    if (!message) {
      return new Response(
        JSON.stringify({
          reply: "اكتب سؤالك عن التخصصات أو الدكاترة أو المواعيد المتاحة وهرد عليك فورًا.",
          intent: "empty",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const norm = normalizeArabic(message);

    // Greeting check
    if (
      /^(اهلا|مرحبا|السلام عليكم|سلام|هاي|هلو|صباح الخير|مساء الخير|hi|hello)/.test(
        norm,
      ) &&
      norm.length < 30
    ) {
      return new Response(
        JSON.stringify({
          reply:
            "أهلًا بيك في العيادة الذكية! 🏥\nتقدر تسألني عن:\n• التخصصات المتاحة وأسعار الكشف\n• مواعيد دكتور معين (مثال: عايز كشف عيون بكرة 5 العصر)\n• أقرب المواعيد الفاضية المتاحة للحجز",
          intent: "greet",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseKey =
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
      Deno.env.get("SUPABASE_ANON_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseKey);

    const [{ data: deptsData }, { data: docsData }] = await Promise.all([
      supabase.from("departments").select("id, name").order("id"),
      supabase
        .from("doctors")
        .select("id, name, specialty, department_id, price, rating")
        .order("id"),
    ]);

    const departments = (deptsData ?? []) as DepartmentRow[];
    const doctors = (docsData ?? []) as DoctorRow[];

    const { matched, spec } = findDoctorsByQuery(norm, doctors);

    if (matched.length === 0 && !isClinicRelated(norm)) {
      return new Response(
        JSON.stringify({
          reply:
            "أنا مساعد العيادة الذكية، أقدر أساعدك فقط في التخصصات، الدكاترة، أسعار الكشف، والمواعيد المتاحة والحجز. 🩺",
          intent: "out_of_scope",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // List specialties / departments
    if (
      (norm.includes("تخصص") || norm.includes("اقسام") || norm.includes("قسم")) &&
      matched.length === 0
    ) {
      const lines = departments.map((dep) => {
        const count = doctors.filter((d) => d.department_id === dep.id).length;
        return `• ${dep.name} (${count} ${count === 1 ? "دكتور" : "دكاترة"})`;
      });
      return new Response(
        JSON.stringify({
          reply: `التخصصات المتاحة في العيادة حاليًا:\n${lines.join("\n")}\n\nاكتب اسم التخصص اللي محتاجه عشان أقولك الدكاترة والمواعيد المتاحة.`,
          intent: "list_specialties",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // General doctors / prices / schedules inquiry without specific doctor or specialty
    if (matched.length === 0) {
      const lines = doctors.map(
        (d) =>
          `• ${d.name} (${d.specialty ?? "عام"}) — الكشف ${d.price ?? 250} ج.م ⭐ ${d.rating ?? 5}`,
      );
      return new Response(
        JSON.stringify({
          reply: `دي قائمة الدكاترة المتاحين في العيادة:\n${lines.join("\n")}\n\nلو عايز تسأل على معاد محدد اكتب مثلًا: "في كشف عيون بكرة الساعة 5؟"`,
          intent: "list_doctors",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Specific doctor or specialty slot availability check
    const dateInfo = extractDate(norm);
    const requestedTime = extractTime(norm);
    const targetDoc = matched[0];

    const { data: apptsData } = await supabase
      .from("appointments")
      .select("doctor_id, appointment_date, appointment_time, status")
      .eq("appointment_date", dateInfo.iso)
      .in(
        "doctor_id",
        matched.map((d) => d.id),
      )
      .neq("status", "cancelled");

    const bookedByDoc = new Map<number, Set<string>>();
    for (const a of (apptsData ?? []) as AppointmentRow[]) {
      if (!a.doctor_id) continue;
      if (!bookedByDoc.has(a.doctor_id)) {
        bookedByDoc.set(a.doctor_id, new Set());
      }
      bookedByDoc.get(a.doctor_id)!.add(a.appointment_time.slice(0, 5));
    }

    const docBooked = bookedByDoc.get(targetDoc.id) ?? new Set<string>();
    const availableSlots = CLINIC_SLOTS.filter((s) => !docBooked.has(s));

    // Price-only question
    if (
      (norm.includes("سعر") || norm.includes("بكام") || norm.includes("كام")) &&
      !requestedTime
    ) {
      const priceLines = matched.map(
        (d) => `• ${d.name} (${d.specialty ?? ""}): ${d.price ?? 250} ج.م`,
      );
      return new Response(
        JSON.stringify({
          reply: `أسعار الكشف ${spec ? `في تخصص ${spec}` : ""}:\n${priceLines.join("\n")}`,
          intent: "check_price",
          suggested_doctor_id: targetDoc.id,
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (requestedTime) {
      const isAvailable =
        CLINIC_SLOTS.includes(requestedTime) && !docBooked.has(requestedTime);

      if (isAvailable) {
        return new Response(
          JSON.stringify({
            reply: `أيوة متاح! ✅\n• الدكتور: ${targetDoc.name} (${targetDoc.specialty ?? ""})\n• اليوم: ${dateInfo.label}\n• الساعة: ${formatTimeAr(requestedTime)}\n• سعر الكشف: ${targetDoc.price ?? 250} ج.م\n\nتقدر تضغط "احجز المعاد ده" لتأكيد الحجز فورًا.`,
            intent: "check_slot",
            available: true,
            suggested_doctor_id: targetDoc.id,
            suggested_date: dateInfo.iso,
            suggested_time: requestedTime,
          }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      // Suggest closest 3 alternative slots
      const reqMins = toMinutes(requestedTime);
      const closest3 = [...availableSlots]
        .sort(
          (a, b) =>
            Math.abs(toMinutes(a) - reqMins) - Math.abs(toMinutes(b) - reqMins),
        )
        .slice(0, 3);

      const altText =
        closest3.length > 0
          ? closest3.map((s) => `• ${formatTimeAr(s)}`).join("\n")
          : "مفيش مواعيد متاحة في اليوم ده، جرب يوم تاني.";

      return new Response(
        JSON.stringify({
          reply: `للأسف معاد ${formatTimeAr(requestedTime)} ${dateInfo.label} مع ${targetDoc.name} مش متاح.\n\nأقرب 3 مواعيد فاضية متاحة:\n${altText}`,
          intent: "check_slot",
          available: false,
          alternatives: closest3,
          suggested_doctor_id: targetDoc.id,
          suggested_date: dateInfo.iso,
          suggested_time: closest3[0] ?? null,
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // No specific time requested: show available doctors and their top slots
    const docSummary = matched
      .slice(0, 3)
      .map((d) => {
        const b = bookedByDoc.get(d.id) ?? new Set<string>();
        const free = CLINIC_SLOTS.filter((s) => !b.has(s))
          .slice(0, 4)
          .map(formatTimeAr)
          .join("، ");
        return `• ${d.name} (${d.price ?? 250} ج.م ⭐ ${d.rating ?? 5})\n  المواعيد المتاحة ${dateInfo.label}: ${free || "ممتلئ"}`;
      })
      .join("\n\n");

    return new Response(
      JSON.stringify({
        reply: `${spec ? `دكاترة تخصص ${spec}` : targetDoc.name}:\n\n${docSummary}`,
        intent: "check_doctor",
        suggested_doctor_id: targetDoc.id,
        suggested_date: dateInfo.iso,
        suggested_time: availableSlots[0] ?? null,
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({
        reply: "حصلت مشكلة بسيطة أثناء البحث في المواعيد، جرب تاني.",
        error: String(err),
      }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
