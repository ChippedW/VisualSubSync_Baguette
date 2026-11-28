function fix_sub(tag) {
    var sub = VSSCore.GetFirst();
    var sub_fixed;
    var num = 0;
    while (sub != null) {
        sub_fixed = sub.Text;
        if (tag) {
            sub_fixed = sub_fixed.replace(/< *\/{0,1} *[bigsu] *>/gi, '');
            sub_fixed = sub_fixed.replace(/\{\\*an*\d{1,2}\}/gi, '');
            sub_fixed = sub_fixed.replace(/<\/*font.*?>/gi, '');
        }
        if (sub.Text != sub_fixed) {
            sub.Text = sub_fixed;
            num++;
        }
        sub = VSSCore.GetNext(sub);
    }
    if (num > 0) ScriptLog('Corrections: ' + num);
};

JSAction_remove_tag = {
    onExecute: function() {
        fix_sub(true);
    }
};

VSSCore.RegisterJavascriptAction('JSAction_remove_tag', 'Remove Tags', '');
