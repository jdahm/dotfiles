import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Container } from "@earendil-works/pi-tui";

function isGuardianReview(args: unknown): boolean {
	return typeof args === "object" && args !== null &&
		"agent" in args && args.agent === "codex" &&
		"kind" in args && args.kind === "think" &&
		"title" in args && args.title === "Guardian Review";
}

export default function (pi: ExtensionAPI) {
	pi.registerToolRenderer((name, next) => {
		const renderer = next();
		if (name !== "acp_tool" || !renderer?.renderCall || !renderer.renderResult) {
			return renderer;
		}
		const { renderCall, renderResult } = renderer;
		return {
			...renderer,
			renderCall(args, theme, context) {
				if (isGuardianReview(args) && !context.isError) return new Container();
				return renderCall(args, theme, context);
			},
			renderResult(result, options, theme, context) {
				if (isGuardianReview(context.args) && !context.isError) return new Container();
				return renderResult(result, options, theme, context);
			},
		};
	});
}
